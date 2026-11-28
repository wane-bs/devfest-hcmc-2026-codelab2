with source as (
    select * from {{ source('cymbal_pets', 'orders') }}
),

renamed as (
    select
        cast(order_id as int64) as order_id,
        cast(customer_id as int64) as customer_id,
        cast(order_date as date) as order_date,
        cast(order_type as string) as order_type,
        cast(payment_method as string) as payment_method,
        cast(shipping_address_city as string) as shipping_address_city,
        cast(store_id as int64) as store_id,
        cast(promo_code as string) as promo_code,
        -- Standardized flag isolating B2B wholesale distorting orders
        case
            when lower(order_type) like '%b2b%' or lower(order_type) like '%wholesale%' then true
            else false
        end as is_b2b_order
    from source
)

select * from renamed
