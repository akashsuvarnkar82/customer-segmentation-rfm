# Customer Segmentation Analysis — Online Retail

## Project Overview
This project segments 5,360 customers from a real UK e-commerce dataset using RFM (Recency, Frequency, Monetary) analysis. The goal is to identify high-value customers, at-risk customers, and lost customers to enable targeted marketing strategies.

## Dashboard Preview
![Dashboard Preview](dashboard_preview.png)

## Key Findings
- **Champions (24%)** — 1,309 customers with avg spend of ~£9,000. These are the most valuable customers and should be rewarded with loyalty programs.
- **At Risk (461 customers)** — Previously active buyers who haven't purchased recently. A targeted win-back email campaign is recommended.
- **Lost (1,035 customers)** — Churned customers with lowest RFM scores. Cost of reacquisition should be weighed against focusing on Champions.
- **Top Customer (ID: 18102)** — Spent £5,97,336 across 142 orders. Warrants a dedicated account manager.
- **Loyal Customers (827)** — Consistent buyers worth retaining through exclusive offers.

## Tools Used
| Tool | Purpose |
|---|---|
| Microsoft Excel | Data cleaning and dashboard |
| PostgreSQL | RFM analysis using SQL |
| pgAdmin 4 | Database management |

## Dataset
- **Source:** Online Retail II UCI — [Kaggle](https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci)
- **Size:** 1,048,575 rows (raw) → 5,360 unique customers (after cleaning)
- **Period:** December 2009 — December 2011
- **Country:** Primarily United Kingdom

## Data Cleaning Steps
1. Removed rows with blank Customer ID (~25% of raw data)
2. Removed cancelled orders (Invoice starting with "C")
3. Removed negative and zero quantity rows
4. Added `TotalPrice = Quantity × UnitPrice` column
5. Fixed date formatting for SQL import
6. Final clean dataset: ~379,000 rows

## RFM Methodology
RFM scoring assigns each customer a score of 1–5 for each dimension:

| Dimension | Description | Higher = Better? |
|---|---|---|
| Recency | Days since last purchase | Yes |
| Frequency | Number of unique orders | Yes |
| Monetary | Total amount spent | Yes |

Scores are calculated using `NTILE(5)` window function in PostgreSQL, then combined into customer segments using a `CASE` statement.

## Customer Segments
| Segment | Customers | Criteria |
|---|---|---|
| Champions | 1,309 | R≥4, F≥4, M≥4 |
| Loyal Customers | 827 | F≥4 |
| Promising | — | R≥3, F≤2 |
| At Risk | 461 | R≤2, F≥3 |
| Need Attention | — | Others |
| Lost | 1,035 | R=1, F=1 |

## Files in This Repository
```
customer-segmentation-rfm/
│
├── rfm_analysis.sql                      # Full SQL query (CTEs + NTILE + CASE)
├── customer_segmentation_dashboard.xlsx  # Excel dashboard with charts
├── dashboard_preview.png                 # Dashboard screenshot
└── README.md                             # This file
```

## SQL Highlight
```sql
WITH rfm_base AS (
  SELECT
    customer_id,
    MAX(invoice_date)                        AS last_purchase,
    CURRENT_DATE - MAX(invoice_date)         AS recency_days,
    COUNT(DISTINCT invoice)                  AS frequency,
    ROUND(SUM(total_price)::NUMERIC, 2)      AS monetary
  FROM retail
  WHERE customer_id IS NOT NULL AND customer_id != ''
  GROUP BY customer_id
),
rfm_scored AS (
  SELECT *,
    6 - NTILE(5) OVER (ORDER BY recency_days) AS r_score,
    NTILE(5) OVER (ORDER BY frequency)        AS f_score,
    NTILE(5) OVER (ORDER BY monetary)         AS m_score
  FROM rfm_base
)
SELECT *, CASE
  WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
  WHEN f_score >= 4                                    THEN 'Loyal Customers'
  WHEN r_score >= 3 AND f_score <= 2                   THEN 'Promising'
  WHEN r_score <= 2 AND f_score >= 3                   THEN 'At Risk'
  WHEN r_score = 1  AND f_score = 1                    THEN 'Lost'
  ELSE 'Need Attention'
END AS segment
FROM rfm_scored
ORDER BY monetary DESC;
```

## Skills Demonstrated
- Data cleaning in Excel
- SQL — CTEs, Window Functions (NTILE), GROUP BY, CASE statements
- RFM analysis — business segmentation methodology
- Dashboard design — charts, metric cards, business insights
- PostgreSQL + pgAdmin

## Author
**[Your Name]**  
Aspiring Data Analyst  
[LinkedIn Profile URL] | [GitHub Profile URL]
