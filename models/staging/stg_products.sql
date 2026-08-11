{{ config(alias='stg_products') }}

with source_data as (
    select * from {{ source('raw', 'raw_products') }}
),

typed as (
    select
        try_to_number(product_id) as product_id,
        nullif(trim(product_name), '') as product_name,
        nullif(trim(category), '') as category,
        try_to_decimal(unit_price, 18, 2) as unit_price,
        upper(nullif(trim(active_flag), '')) as active_flag,
        try_to_timestamp_ntz(created_at) as created_at,
        try_to_timestamp_ntz(updated_at) as updated_at,
        source_file,
        source_row_number,
        loaded_at
    from source_data
)

select *
from typed
where product_id is not null
qualify row_number() over (
    partition by product_id
    order by updated_at desc nulls last, loaded_at desc
) = 1
