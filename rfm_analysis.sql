CREATE TABLE retail (
  invoice       TEXT,
  stock_code    TEXT,
  description   TEXT,
  quantity      INT,
  invoice_date  DATE,
  price         NUMERIC(10,2),
  customer_id   TEXT,
  country       TEXT,
  total_price   NUMERIC(10,2)
);

SELECT * FROM retail;


WITH rfm_base AS (
  SELECT
    customer_id,
    MAX(invoice_date)                         AS last_purchase,
    CURRENT_DATE - MAX(invoice_date)          AS recency_days,
    COUNT(DISTINCT invoice)                   AS frequency,
    ROUND(SUM(total_price)::NUMERIC, 2)       AS monetary
  FROM retail
  WHERE customer_id IS NOT NULL
    AND customer_id != ''
  GROUP BY customer_id
),
rfm_scored AS (
  SELECT *,
    6 - NTILE(5) OVER (ORDER BY recency_days) AS r_score,
    NTILE(5) OVER (ORDER BY frequency)        AS f_score,
    NTILE(5) OVER (ORDER BY monetary)         AS m_score
  FROM rfm_base
)
SELECT *,
  CASE
    WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
    WHEN f_score >= 4                                    THEN 'Loyal Customers'
    WHEN r_score >= 3 AND f_score <= 2                   THEN 'Promising'
    WHEN r_score <= 2 AND f_score >= 3                   THEN 'At Risk'
    WHEN r_score = 1  AND f_score = 1                    THEN 'Lost'
    ELSE 'Need Attention'
  END AS segment
FROM rfm_scored
ORDER BY monetary DESC;