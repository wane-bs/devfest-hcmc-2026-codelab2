with source as (
    select * from {{ source('cymbal_pets', 'order_items') }}
),

renamed as (
    select
        cast(order_item_id as int64) as order_item_id,
        cast(order_id as int64) as order_id,
        cast(product_id as int64) as product_id,
        cast(quantity as int64) as quantity,
        cast(price as float64) as line_item_price
    from source
)

select * from renamed
