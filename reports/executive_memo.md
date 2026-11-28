# Executive Memo: January 2025 AOV Anomaly Root-Cause & Policy Action Plan

**To:** Chief Financial Officer (CFO) & Chief Technology Officer (CTO), Cymbal Pets  
**From:** Data & Analytics Engineering Team  
**Date:** 2025-02-17  
**Subject:** Resolution of -6.69% Overall AOV Drop in Jan 2025 & 30-Day Forecast

---

## 1. Executive Summary

- **Symptom:** Overall Average Order Value (AOV) dropped **-6.69%** in January 2025 (from **$110.10** in Dec 2024 to **$102.74** in Jan 2025), despite total monthly net revenue increasing slightly from **$12.14M** to **$12.48M**.
- **Root Cause (Verified Across 3 Data Sources):** The drop was **not** caused by retail demand erosion. Pure **B2C Retail AOV remained stable at $109.74** (vs. $110.10 in Dec 2024, rebounding to $110.72 in Feb 2025). Instead, **100 newly onboarded Business (B2B) accounts** in Cloud SQL (`cymbal_pets_ops.customers`, signed up `2025-01-01` to `2025-01-28`) exploited the `BIGORDER25` promotional campaign (`25% off`, `min_order_quantity: 2`, **$0 minimum spend**) by splitting bulk purchases into **25,000 small orders** (~250 orders/account) at **$75.72 AOV**, representing **20.59%** of all Jan 2025 order volume.
- **Semantic Layer Fix:** Deployed `fct_customer_orders` (partitioned by `order_date`, clustered by `customer_channel, promo_code`, 1-row-per-order grain enforced via `QUALIFY ROW_NUMBER()` and `unique`/`not_null` dbt tests) and governed `retail_aov` in MetricFlow (`models/semantic/metrics.yml`).

---

## 2. Empirical Reconciliation (`fct_customer_orders` & Cloud SQL)

| Period | Overall Orders | Overall AOV | B2C Retail AOV | B2B Wholesale Orders | B2B AOV | B2B Share | Net Revenue |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **2024-10** | 68,883 | $110.48 | $110.48 | 0 | — | 0.00% | $7,610,053.97 |
| **2024-11** | 73,638 | $110.05 | $110.05 | 0 | — | 0.00% | $8,104,123.01 |
| **2024-12** | 110,274 | $110.10 | $110.10 | 0 | — | 0.00% | $12,140,942.48 |
| **2025-01** | 121,439 | **$102.74** | **$109.74** | **25,000** | **$75.72** | **20.59%** | $12,476,072.76 |
| **2025-02** *(to 02-16)* | 35,368 | $110.72 | $110.72 | 0 | — | 0.00% | $3,916,047.57 |

- **Promo Attribution (`promo_events.json`):** `23,005` of `25,000` B2B orders (**92.02%**) applied `BIGORDER25` (`2025-01-01` to `2025-01-31`).

---

## 3. 30-Day BigQuery ML Forecast (`ARIMA_PLUS`, 95% CI)

Trained on `cymbal_pets_marts.fct_customer_orders` (`sql/04_forecast.sql`, revenue-neutral order consolidation, 30-day horizon `2025-02-17` to `2025-03-18`):

| Scenario | Day 1 Forecast (`2025-02-17`) | Day 30 Forecast (`2025-03-18`) | 30-Day Avg | 95% Confidence Interval (Day 30) | Impact vs. Baseline |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Scenario A: Baseline (Unmitigated)** | $110.10 | **$107.44** | $107.72 | [$103.68, $111.19] | — |
| **Scenario B: $150 B2B Min Threshold** | $111.12 | **$111.48** | $111.12 | [$106.63, $116.32] | **+$4.04 (+3.76%)** |

- Enforcing a **$150 minimum order value** on B2B promotional codes (revenue-neutral consolidation) eliminates order-splitting incentives, lifting projected Day 30 AOV by **+$4.04 (+3.76%)** (30-day average **+$3.40 / +3.16%**) and eliminating **~12,782** redundant split transactions (consolidating `22,991` sub-$150 B2B orders into `~10,209` orders at constant `$1.53M` spend).

---

## 4. Quantified Next Steps & Ownership

| # | Action Item | Quantified Threshold / Target | Expected Financial & Ops Impact | Owner | Timeline |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 1 | **Enforce Minimum Spend on B2B Promos** | Require `order_amount >= $150` (in addition to `min_order_quantity >= 2`) for all `B2B-Wholesale` vouchers (`BIGORDER25` successor) | **+$4.04 (+3.76%)** Day-30 overall AOV uplift; consolidates ~22,991 sub-$150 B2B split orders into ~10,209 orders | **Marketing Ops & Pricing** | Immediate (before next B2B campaign) |
| 2 | **Cap Daily Redemptions per B2B Account** | Max **2 promo redemptions / `customer_id` / week** | Prevents single accounts from generating ~250 micro-orders/month; protects fulfillment margin | **B2B Sales & Platform Eng** | Within 7 days |
| 3 | **Adopt `retail_aov` as Board KPI** | Query `models/semantic/metrics.yml` (`retail_aov`) for B2C health; track `b2b_aov` separately | 100% elimination of cross-channel AOV distortion in executive reporting | **Data & BI Engineering** | Completed (`dbt build` 37/37 PASS) |
| 4 | **Automated Anomaly Alerting** | Trigger alert if `b2b_order_share > 10%` or `overall_aov` deviates `> 3%` WoW | Early detection within 24h instead of end-of-month review | **Data Engineering** | Within 14 days |
