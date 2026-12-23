-- Q1 Delivered orders after cleaning
SELECT count(*) AS delivered_orders FROM orders_clean;
-- Q2 Net GMV by city since launch
SELECT city, round(sum(gmv-refund),2) AS net_gmv FROM orders_clean WHERE since_launch GROUP BY 1 ORDER BY 2 DESC;
-- Q3 Night share of orders since launch (%)
SELECT round(100.0*avg((period='night')::INT),2) AS night_share_pct FROM orders_clean WHERE since_launch;
-- Q4 Average order value since launch
SELECT period, round(avg(gmv),2) AS aov FROM orders_clean WHERE since_launch GROUP BY 1 ORDER BY 1 DESC;
-- Q5 On-time % since launch
SELECT period, round(100.0*avg((delivered_minutes<=promised_minutes)::INT),2) AS on_time_pct FROM orders_clean WHERE since_launch GROUP BY 1 ORDER BY 1 DESC;
-- Q6 Contribution margin per order since launch
SELECT period, round((sum(net_revenue-rider_cost-packaging)
  - CASE WHEN period='night' THEN (SELECT sum(cost) FROM night_cost) ELSE 0 END)/count(*),2) AS cm_per_order
FROM orders_clean WHERE since_launch GROUP BY period ORDER BY period DESC;
-- Q7 Night contribution margin per order by city (worst first)
WITH o AS (SELECT city, count(*) n, sum(net_revenue-rider_cost-packaging) m FROM orders_clean
           WHERE since_launch AND period='night' GROUP BY 1),
     s AS (SELECT city, sum(cost) c FROM night_cost GROUP BY 1)
SELECT city, round((m-c)/n,2) AS night_cm_per_order FROM o JOIN s USING (city) ORDER BY 2;
-- Q8 Night repeat rate (%)
SELECT round(100.0*avg((n>=2)::INT),2) AS night_repeat_pct FROM
 (SELECT customer_id, count(*) n FROM orders_clean WHERE since_launch AND period='night' GROUP BY 1);
-- Q9 Refund rate since launch (% of GMV)
SELECT period, round(100*sum(refund)/sum(gmv),3) AS refund_rate_pct FROM orders_clean WHERE since_launch GROUP BY 1 ORDER BY 1 DESC;
