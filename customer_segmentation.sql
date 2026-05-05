SELECT * FROM online_retail;

DELETE FROM online_retail
WHERE customerid IS NULL;

DELETE FROM online_retail
WHERE invoiceno LIKE 'C%';

DELETE FROM online_retail
WHERE quantity <= 0;

DELETE FROM online_retail
WHERE unitprice <= 0;

DROP TABLE IF EXISTS rfm_metric;

CREATE TABLE rfm_metric AS
SELECT customerid,
MAX(invoicedate) AS last_purchase,
COUNT(DISTINCT invoiceno) AS frequency,
SUM(quantity * unitprice) AS monetary,
(SELECT MAX(invoicedate)::date FROM online_retail) - MAX(invoicedate)::date AS recency
FROM online_retail
GROUP BY customerid;

SELECT MIN(recency), MAX(recency)
FROM rfm_metric;

ALTER TABLE rfm_metric ADD COLUMN segment VARCHAR(20);
UPDATE rfm_metric
SET segment= CASE
WHEN recency<=50 AND frequency>=7 AND monetary>=4000 THEN 'High Value'
WHEN recency<=100 AND frequency>=3 AND monetary>=2000 THEN 'Medium Value'
ELSE 'Low Value'
END;

SELECT segment, COUNT(*) FROM rfm_metric
GROUP BY segment;

SELECT segment,
       COUNT(*) AS customers,
       SUM(monetary) AS total_revenue,
       ROUND(100.0 * SUM(monetary) / 
            (SELECT SUM(monetary) FROM rfm_metric), 2) AS revenue_percent
FROM rfm_metric
GROUP BY segment
ORDER BY total_revenue DESC;

SELECT customerid, ROUND(monetary/frequency,2) AS avg_order_value FROM rfm_metric
ORDER BY avg_order_value DESC
LIMIT 10;

SELECT description, SUM(quantity*unitprice) AS revenue FROM online_retail
GROUP BY description
ORDER BY revenue DESC;

SELECT * FROM rfm_metric;

