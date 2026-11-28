with orders as (
    select * from {{ ref('stg_orders') }}
),

order_items as (
    select * from {{ ref('stg_order_items') }}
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
)

select * from final
