{{
  config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='merge',
    partition_by={
      'field': 'order_date',
      'data_type': 'date',
      'granularity': 'day'
    },
    cluster_by=['customer_channel', 'promo_code']
  )
}}

with orders as (
    select * from {{ ref('stg_orders') }}
    {% if is_incremental() %}
    where order_date >= (select date_sub(max(order_date), interval 3 day) from {{ this }})
    {% endif %}
),

order_items as (
    select * from {{ ref('stg_order_items') }}
),

promo_events as (
    select * from {{ ref('stg_promo_events') }}
),

order_aggregates as (
    select
        order_id,
        round(sum(line_item_price), 2) as order_amount,
        sum(quantity) as total_items_count
    from order_items
    group by order_id
),

final as (
    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_type,
        o.payment_method,
        o.shipping_address_city,
        o.store_id,
        o.promo_code,
        p.promo_id,
        p.campaign_name,
        coalesce(p.discount_value, 0.0) as discount_value,
        (o.promo_code is not null) as has_promo,
        o.is_b2b_order,
        -- Standardized customer channel classification
        case
            when o.is_b2b_order then 'B2B Wholesale'
            else 'B2C Retail'
        end as customer_channel,
        coalesce(a.order_amount, 0.0) as order_amount,
        coalesce(a.total_items_count, 0) as total_items_count
    from orders o
    left join order_aggregates a
        on o.order_id = a.order_id
    left join promo_events p
        on o.promo_code = p.promo_code
    -- Fan-out guard: strictly preserve 1-row-per-order grain even if promo_events has overlapping campaigns
    qualify row_number() over (
        partition by o.order_id
        order by p.start_date desc nulls last, p.promo_id asc nulls last
    ) = 1
)

select * from final
