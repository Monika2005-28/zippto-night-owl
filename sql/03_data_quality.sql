-- Q10 Duplicate order rows removed
SELECT (SELECT count(*) FROM std_orders) - (SELECT count(*) FROM dedup) AS duplicate_rows;
-- Q11 Raw rows stamped in UTC
SELECT count(*) AS utc_rows FROM raw_orders WHERE created_at LIKE '%Z';
