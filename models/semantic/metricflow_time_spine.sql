with days as (
    select
        date_add(date '2020-01-01', interval day_offset day) as date_day
    from unnest(generate_array(0, 365 * 10)) as day_offset
)

select
    cast(date_day as date) as date_day
from days
