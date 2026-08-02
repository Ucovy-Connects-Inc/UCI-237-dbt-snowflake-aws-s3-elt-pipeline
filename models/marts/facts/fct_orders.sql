{{
    config(
        materialized='incremental',
        unique_key='order_id',
        incremental_strategy='merge',
        on_schema_change='sync_all_columns',
        cluster_by=['order_date']
    )
}}

with orders as (
    select *
    from {{ ref('stg_orders') }}

    {% if is_incremental() %}
      where updated_at >= (
          select coalesce(dateadd('day', -1, max(updated_at)), '1900-01-01'::timestamp_ntz)
          from {{ this }}
      )
    {% endif %}
),

current_customers as (
    select *
    from {{ ref('dim_customers') }}
    where is_current = true
),

products as (
    select * from {{ ref('dim_products') }}
)

select
    o.order_id,
    c.customer_key,
    p.product_key,
    o.customer_id,
    o.product_id,
    o.order_date,
    o.order_ts,
    o.quantity,
    o.unit_price,
    o.order_amount,
    o.order_status,
    o.updated_at,
    current_timestamp() as dbt_loaded_at
from orders o
left join current_customers c
    on o.customer_id = c.customer_id
left join products p
    on o.product_id = p.product_id
