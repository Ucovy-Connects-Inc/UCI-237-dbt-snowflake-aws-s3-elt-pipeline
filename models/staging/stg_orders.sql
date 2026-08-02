{{ config(alias='stg_orders') }}

with source_data as (
    select * from {{ source('raw', 'raw_orders') }}
),

typed as (
    select
        try_to_number(order_id) as order_id,
        try_to_number(customer_id) as customer_id,
        try_to_number(product_id) as product_id,
        try_to_number(quantity) as quantity,
        try_to_decimal(unit_price, 18, 2) as unit_price,
        upper(nullif(trim(order_status), '')) as order_status,
        try_to_timestamp_ntz(order_ts) as order_ts,
        to_date(try_to_timestamp_ntz(order_ts)) as order_date,
        try_to_timestamp_ntz(updated_at) as updated_at,
        round(try_to_number(quantity) * try_to_decimal(unit_price, 18, 2), 2) as order_amount,
        source_file,
        source_row_number,
        loaded_at
    from source_data
)

select *
from typed
where order_id is not null
qualify row_number() over (
    partition by order_id
    order by updated_at desc nulls last, loaded_at desc
) = 1
