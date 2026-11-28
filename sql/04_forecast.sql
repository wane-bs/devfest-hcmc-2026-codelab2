-- Task 04: 30-Day Daily AOV Forecast with BigQuery ML (ARIMA_PLUS)
-- Compares two scenarios across a 30-day horizon (2025-02-17 to 2025-03-18)
-- with 95% prediction intervals (lower_bound, upper_bound):
--   Scenario A (Baseline): Overall AOV under unmitigated B2B order-splitting (including Jan 2025 anomaly)
--   Scenario B ($150 B2B Min Threshold): Overall AOV when B2B orders < $150 are consolidated/prevented

-- Step 1: Materialize daily AOV training series for both scenarios
CREATE OR REPLACE TABLE `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.daily_aov_scenarios_train` AS
WITH daily_base AS (
  SELECT
    order_date,
    -- Scenario A: Observed overall daily AOV
    SAFE_DIVIDE(SUM(order_amount), COUNT(order_id)) AS baseline_aov,
    -- Scenario B: Revenue-neutral consolidation where B2B orders < $150 are consolidated to >= $150 min threshold
    SAFE_DIVIDE(
      SUM(order_amount),
      COUNTIF(NOT is_b2b_order OR order_amount >= 150)
      + SAFE_DIVIDE(SUM(IF(is_b2b_order AND order_amount < 150, order_amount, 0)), 150.0)
    ) AS policy_150_aov
  FROM `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.fct_customer_orders`
  WHERE order_date BETWEEN DATE '2024-01-01' AND DATE '2025-02-16'
  GROUP BY order_date
)
SELECT order_date, 'baseline_unmitigated' AS scenario, baseline_aov AS daily_aov FROM daily_base
UNION ALL
SELECT order_date, 'policy_b2b_min_150' AS scenario, policy_150_aov AS daily_aov FROM daily_base;

-- Step 2: Train multi-series ARIMA_PLUS model in BigQuery ML
CREATE OR REPLACE MODEL `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.aov_forecast_model`
OPTIONS(
  MODEL_TYPE = 'ARIMA_PLUS',
  TIME_SERIES_TIMESTAMP_COL = 'order_date',
  TIME_SERIES_DATA_COL = 'daily_aov',
  TIME_SERIES_ID_COL = 'scenario',
  HORIZON = 30,
  AUTO_ARIMA = TRUE,
  DATA_FREQUENCY = 'DAILY'
) AS
SELECT
  order_date,
  scenario,
  daily_aov
FROM `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.daily_aov_scenarios_train`;

-- Step 3: Forecast 30 days ahead with 95% confidence bounds
SELECT
  scenario,
  CAST(forecast_timestamp AS DATE) AS forecast_date,
  ROUND(forecast_value, 2) AS forecast_aov_usd,
  ROUND(prediction_interval_lower_bound, 2) AS ci_95_lower_usd,
  ROUND(prediction_interval_upper_bound, 2) AS ci_95_upper_usd
FROM ML.FORECAST(
  MODEL `devfest-hcmc-2026-gdgoc.cymbal_pets_marts.aov_forecast_model`,
  STRUCT(30 AS horizon, 0.95 AS confidence_level)
)
ORDER BY scenario, forecast_date;
