# Metrics Specification & Cross-Source Reconciliation (`docs/metrics_spec.md`)

**Project:** `devfest-hcmc-2026-gdgoc` | **Dataset:** `cymbal_pets` / `cymbal_pets_marts`  
**Owner:** Data & Analytics Engineering — Cymbal Pets  
**Semantic Layer:** `models/semantic/semantic_models.yml` & `models/semantic/metrics.yml`

---

## 1. Core KPI Definitions & Formulas

| Metric Name | Display Label | Formula (Numerator / Denominator) | Grain & Scope |
| :--- | :--- | :--- | :--- |
| `overall_aov` | Overall Average Order Value | $\frac{\sum \text{order\_amount}}{\text{COUNT}(\text{order\_id})}$ | All orders (`fct_customer_orders`, 1 row = 1 `order_id`) |
| `retail_aov` | Standardized Retail AOV | $\frac{\sum_{i \in \text{B2C}} \text{order\_amount}_i}{\text{COUNT}(\text{order\_id}_i \mid \neg \text{is\_b2b\_order})}$ | Pure B2C Retail (`Online`, `Offline`), isolating out B2B distortion |
| `b2b_aov` | B2B Wholesale AOV | $\frac{\sum_{i \in \text{B2B}} \text{order\_amount}_i}{\text{COUNT}(\text{order\_id}_i \mid \text{is\_b2b\_order})}$ | B2B Wholesale channel (`order_type = 'B2B-Wholesale'`) |
| `net_revenue` (`total_order_amount`) | Net Revenue (USD) | $\sum \text{line\_item\_price}$ | Sum of `order_items.price` (discounts already applied) |
| `b2b_order_share` | B2B Order Share (%) | $\frac{\text{COUNT}(\text{order\_id} \mid \text{is\_b2b\_order})}{\text{COUNT}(\text{order\_id})}$ | Share of order volume from B2B accounts |
| `promo_rate` | Promotional Order Rate (%) | $\frac{\text{COUNT}(\text{order\_id} \mid \text{promo\_code IS NOT NULL})}{\text{COUNT}(\text{order\_id})}$ | Share of orders applying a promotional voucher |

---

## 2. Grain & Anti-Fan-Out Governance

- **Canonical Grain:** `fct_customer_orders` is strictly **1 row per `order_id`**.
- **Order Items Aggregation:** `stg_order_items` is pre-aggregated (`SUM(line_item_price)`, `SUM(quantity)`) by `order_id` prior to joining `stg_orders`.
- **Promo Events Join Guard:** Joining `stg_promo_events` on `promo_code` uses `QUALIFY ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY p.start_date DESC NULLS LAST, p.promo_id ASC NULLS LAST) = 1` to guarantee zero 1:N fan-out.
- **Automated Tests:** `unique` and `not_null` enforced on `order_id` in `models/marts/schema.yml`.

---

## 3. Cross-Source Reconciliation Matrix (3 Sources)

| Source System | Asset / Table | Join Key | Empirical Record Count | Role in Root-Cause Audit |
| :--- | :--- | :--- | :--- | :--- |
| **BigQuery** | `cymbal_pets.orders` | `order_id`, `customer_id`, `promo_code` | `1,970,000` orders (`2023-01-02` to `2025-02-16`) | Transaction channel (`Online`, `Offline`, `B2B-Wholesale`), `promo_code` usage |
| **BigQuery** | `cymbal_pets.order_items` | `order_id` | Line items aggregated per order | Exact monetary `price` (discounts applied) & `quantity` |
| **Cloud SQL (Postgres)** | `cymbal_pets_ops.customers` (via `EXTERNAL_QUERY` `devfest-hcmc-2026-gdgoc.US.cymbal-pets-cloudsql`) | `customer_id` | `92,100` customers (`92,000` Individual + `100` Business) | Verifies `100` new Business accounts signed up `2025-01-01` to `2025-01-28` |
| **Cloud Storage (GCS)** | `gs://devfest-hcmc-2026-gdgoc-cymbal-pets-raw/promo_events.json` | `promo_code` | `3` campaigns (`PETSUMMER15`, `LOYAL10`, `BIGORDER25`) | Confirms `BIGORDER25` (25% off, `min_order_quantity: 2`, **$0 min spend**, `2025-01-01` to `2025-01-31`) |
