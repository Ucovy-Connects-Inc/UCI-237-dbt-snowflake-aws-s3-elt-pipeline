{% snapshot customers_snapshot %}

{{
    config(
        target_database=env_var('SNOWFLAKE_DATABASE', 'UCI237_DB'),
        target_schema=env_var('SNOWFLAKE_SNAPSHOT_SCHEMA', 'SNAPSHOTS'),
        unique_key='customer_id',
        strategy='timestamp',
        updated_at='updated_at'
    )
}}

select
    customer_id,
    first_name,
    last_name,
    email,
    city,
    state,
    customer_status,
    created_at,
    updated_at
from {{ ref('stg_customers') }}

{% endsnapshot %}
