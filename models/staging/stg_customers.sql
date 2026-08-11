{{ config(alias='stg_customers') }}

with source_data as (
    select * from {{ source('raw', 'raw_customers') }}
),

typed as (
    select
        try_to_number(customer_id) as customer_id,
        nullif(trim(first_name), '') as first_name,
        nullif(trim(last_name), '') as last_name,
        lower(nullif(trim(email), '')) as email,
        nullif(trim(city), '') as city,
        upper(nullif(trim(state), '')) as state,
        upper(nullif(trim(customer_status), '')) as customer_status,
        try_to_timestamp_ntz(created_at) as created_at,
        try_to_timestamp_ntz(updated_at) as updated_at,
        source_file,
        source_row_number,
        loaded_at
    from source_data
)

select *
from typed
where customer_id is not null
qualify row_number() over (
    partition by customer_id
    order by updated_at desc nulls last, loaded_at desc
) = 1
