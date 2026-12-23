-- Q12 Night orders per assigned user since launch, and lift
WITH u AS (SELECT e.customer_id, e.experiment_group g, count(o.order_id) n
  FROM experiment e LEFT JOIN orders_clean o
    ON o.customer_id=e.customer_id AND o.since_launch AND o.period='night' GROUP BY 1,2),
a AS (SELECT g, avg(n) x FROM u GROUP BY 1)
SELECT round(f.x,4) AS free_delivery, round(c.x,4) AS control, round(100*(f.x/c.x-1),2) AS lift_pct
FROM a f, a c WHERE f.g='free_delivery' AND c.g='control';
