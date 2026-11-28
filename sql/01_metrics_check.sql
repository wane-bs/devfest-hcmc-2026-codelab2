-- Task 01: Multi-Source Metrics Reconciliation & Cost-Optimized Anomaly Check
-- Rules: Explicit column projection only (no wildcard scans), early partition filter on order_date.

-- 1. Monthly KPI & Segment Breakdown from Partitioned/Clustered dbt Mart
SELECT
  FORMAT_DATE('%Y-%m', order_date) AS order_month,
  customer_channel,
  COUNT(order_id) AS total_orders,
  ROUND(SUM(order_amount), 2) AS net_revenue_usd,
  ROUND(SAFE_DIVIDE(SUM(order_amount), COUNT(order_id)), 2) AS segment_aov_usd,
  COUNTIF(has_promo) AS promo_orders,
  ROUND(SAFE_DIVIDE(COUNTIF(has_promo), COUNT(order_id)) * 100, 2) AS promo_rate_pct
FROM `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.fct_customer_orders`
WHERE order_date BETWEEN DATE '2024-10-01' AND DATE '2025-02-16'
GROUP BY 1, 2
ORDER BY 1, 2;

-- 2. Overall vs Standardized Retail AOV & B2B Share (Monthly)
SELECT
  FORMAT_DATE('%Y-%m', order_date) AS order_month,
  COUNT(order_id) AS total_orders,
  ROUND(SUM(order_amount), 2) AS net_revenue_usd,
  ROUND(SAFE_DIVIDE(SUM(order_amount), COUNT(order_id)), 2) AS overall_aov_usd,
  ROUND(
    SAFE_DIVIDE(
      SUM(IF(NOT is_b2b_order, order_amount, 0)),
      COUNTIF(NOT is_b2b_order)
    ),
    2
  ) AS retail_aov_usd,
  ROUND(
    SAFE_DIVIDE(
      SUM(IF(is_b2b_order, order_amount, 0)),
      COUNTIF(is_b2b_order)
    ),
    2
  ) AS b2b_aov_usd,
  ROUND(SAFE_DIVIDE(COUNTIF(is_b2b_order), COUNT(order_id)) * 100, 2) AS b2b_order_share_pct
FROM `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.fct_customer_orders`
WHERE order_date BETWEEN DATE '2024-10-01' AND DATE '2025-02-16'
GROUP BY 1
ORDER BY 1;

-- 3. Cross-Source Reconciliation: BigQuery Orders x Cloud SQL Customers (Jan 2025)
WITH cloudsql_customers AS (
  SELECT
    customer_id,
    customer_type,
    signup_date
  FROM EXTERNAL_QUERY(
    'devfest-hcmc-2026-gdgoc.US.cymbal-pets-cloudsql',
    'SELECT customer_id, customer_type, signup_date FROM customers'
  )
)
SELECT
  COALESCE(c.customer_type, 'Guest / Unlinked') AS customer_type,
  COUNT(DISTINCT o.customer_id) AS active_customers,
  COUNT(o.order_id) AS jan_2025_orders,
  COUNTIF(o.promo_code = 'BIGORDER25') AS bigorder25_orders,
  ROUND(SUM(o.order_amount), 2) AS jan_2025_revenue_usd,
  ROUND(SAFE_DIVIDE(SUM(o.order_amount), COUNT(o.order_id)), 2) AS jan_2025_aov_usd
FROM `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.fct_customer_orders` o
LEFT JOIN cloudsql_customers c
  ON o.customer_id = c.customer_id
WHERE o.order_date BETWEEN DATE '2025-01-01' AND DATE '2025-01-31'
GROUP BY 1
ORDER BY 1;
