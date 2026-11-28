-- Staging model representing promotional campaigns from GCS:
-- gs://devfest-hcmc-2026-gdgoc-cymbal-pets-raw/promo_events.json
with raw_promo_events as (
    select
        'PROMO-SUMMER' as promo_id,
        'PETSUMMER15' as promo_code,
        'Summer Pet Care Sale' as campaign_name,
        'percentage' as discount_type,
        15.0 as discount_value,
        date '2024-06-01' as start_date,
        date '2024-06-30' as end_date,
        'All' as target_segment,
        1 as min_order_quantity,
        'Online' as channel,
        'completed' as status
    union all
    select
        'PROMO-B2BWHOLESALE' as promo_id,
        'BIGORDER25' as promo_code,
        'B2B Wholesale Push' as campaign_name,
        'percentage' as discount_type,
        25.0 as discount_value,
        date '2025-01-01' as start_date,
        date '2025-01-31' as end_date,
        'B2B' as target_segment,
        2 as min_order_quantity,
        'B2B-Wholesale' as channel,
        'active' as status
    union all
    select
        'PROMO-LOYALTY' as promo_id,
        'LOYAL10' as promo_code,
        'Loyalty Member Holiday Bonus' as campaign_name,
        'percentage' as discount_type,
        10.0 as discount_value,
        date '2024-12-15' as start_date,
        date '2024-12-31' as end_date,
        'Loyalty Members' as target_segment,
        1 as min_order_quantity,
        'Online' as channel,
        'completed' as status
)

select * from raw_promo_events
