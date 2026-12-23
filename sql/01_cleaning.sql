-- Raw data as loaded
CREATE OR REPLACE TABLE raw_orders AS
SELECT * FROM read_csv('data/orders.csv', header=true, types={'created_at':'VARCHAR'});
CREATE OR REPLACE TABLE stores AS SELECT * FROM 'data/stores.csv';
CREATE OR REPLACE TABLE rider_cost AS SELECT * FROM 'data/cost_rider_by_hour.csv';
CREATE OR REPLACE TABLE experiment AS SELECT * FROM 'data/experiment_assignment.csv';

-- 1) UTC stamps end in 'Z': add 5h30m. 2) Standardise city spellings.
CREATE OR REPLACE TABLE std_orders AS
SELECT * EXCLUDE (created_at, city),
  CASE WHEN created_at LIKE '%Z'
       THEN CAST(replace(replace(created_at,'T',' '),'Z','') AS TIMESTAMP) + INTERVAL '330 minutes'
       ELSE CAST(created_at AS TIMESTAMP) END AS created_ist,
  CASE lower(trim(city))
       WHEN 'bangalore' THEN 'Bengaluru' WHEN 'blr' THEN 'Bengaluru' WHEN 'bengaluru' THEN 'Bengaluru'
       WHEN 'bombay' THEN 'Mumbai' WHEN 'mumbai' THEN 'Mumbai'
       WHEN 'gurgaon' THEN 'Gurugram' WHEN 'gurugram' THEN 'Gurugram'
       WHEN 'hyd' THEN 'Hyderabad' WHEN 'hyderabad' THEN 'Hyderabad' END AS city
FROM raw_orders;

-- 3) One row per order_id (keep the app copy)
CREATE OR REPLACE TABLE dedup AS
SELECT * FROM std_orders
QUALIFY row_number() OVER (PARTITION BY order_id ORDER BY source_system, created_ist) = 1;

-- 4) Delivered, non-test orders with their refunds and costs
CREATE OR REPLACE TABLE orders_clean AS
WITH refunds AS (
  SELECT replace(order_id,'-R','') AS order_id, -sum(gmv) AS refund
  FROM dedup WHERE status='REFUNDED' AND NOT is_test GROUP BY 1)
SELECT d.*, coalesce(r.refund,0) AS refund,
  CASE WHEN hour(d.created_ist) < 4 THEN 'night' ELSE 'day' END AS period,
  d.created_ist >= TIMESTAMP '2026-09-28' AS since_launch,
  0.22*(d.gmv-d.discount) + d.delivery_fee AS net_revenue,
  c.rider_cost_per_order AS rider_cost, 7.0 AS packaging
FROM dedup d
LEFT JOIN refunds r USING (order_id)
JOIN rider_cost c ON c.hour = hour(d.created_ist)
WHERE d.status='DELIVERED' AND NOT d.is_test;

-- Night store cost: every night-enabled store, every night since launch
CREATE OR REPLACE TABLE night_cost AS
SELECT s.city, s.store_id, n.night::DATE AS night, 2300.0 AS cost
FROM stores s,
 (SELECT unnest(generate_series(TIMESTAMP '2026-09-28',
   (SELECT date_trunc('day',max(created_ist)) FROM orders_clean), INTERVAL 1 DAY)) AS night) n
WHERE s.night_enabled;
