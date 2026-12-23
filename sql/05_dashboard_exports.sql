-- FILE: weekly
SELECT date_trunc('week',created_ist)::DATE AS week, city, period, count(*) AS orders,
  sum(gmv) AS gmv, sum(refund) AS refunds, sum(net_revenue) AS net_revenue, sum(rider_cost) AS rider_cost,
  sum(packaging) AS packaging, sum((delivered_minutes<=promised_minutes)::INT) AS on_time
FROM orders_clean GROUP BY ALL ORDER BY ALL;
-- FILE: store_cost
SELECT date_trunc('week',night)::DATE AS week, city, sum(cost) AS store_cost FROM night_cost GROUP BY ALL ORDER BY ALL;
-- FILE: experiment
WITH u AS (SELECT e.customer_id, e.experiment_group,
  count(o.order_id) FILTER (period='night') AS night_orders,
  count(o.order_id) FILTER (period='day') AS day_orders,
  coalesce(sum(o.net_revenue-o.rider_cost-o.packaging),0) AS cm_before_store,
  coalesce(sum(o.delivery_fee) FILTER (period='night'),0) AS night_fees
  FROM experiment e LEFT JOIN orders_clean o ON o.customer_id=e.customer_id AND o.since_launch GROUP BY 1,2)
SELECT experiment_group, count(*) AS users, avg(night_orders) AS night_orders, stddev(night_orders) AS sd_night,
  avg(day_orders) AS day_orders, stddev(day_orders) AS sd_day, avg(cm_before_store) AS cm_per_user,
  stddev(cm_before_store) AS sd_cm, avg((night_orders>0)::INT) AS night_adopters, avg(night_fees) AS night_fees
FROM u GROUP BY 1 ORDER BY 1;
-- FILE: checks
SELECT period, since_launch, count(*) AS orders, avg(delivery_fee) AS fee, avg(discount) AS discount,
  avg((promo_code='NIGHT15')::INT) AS night15, avg(rider_cost) AS rider, avg(net_revenue) AS rev,
  sum(refund) AS refunds FROM orders_clean GROUP BY ALL ORDER BY ALL;
-- FILE: cube
SELECT date_diff('week', TIMESTAMP '2026-08-03', date_trunc('week',created_ist))+1 AS week,
  o.city, store_id, hour(created_ist) AS hour, e.experiment_group AS grp, since_launch,
  count(*) AS orders, sum(gmv) AS gmv, sum(refund) AS refunds,
  sum(net_revenue-rider_cost-packaging) AS margin, sum((delivered_minutes<=promised_minutes)::INT) AS on_time
FROM orders_clean o JOIN experiment e USING (customer_id) GROUP BY ALL ORDER BY ALL;
-- FILE: store_nights
SELECT date_diff('week', TIMESTAMP '2026-08-03', date_trunc('week',night))+1 AS week,
  city, store_id, count(*) AS nights, sum(cost) AS store_cost FROM night_cost GROUP BY ALL ORDER BY ALL;
