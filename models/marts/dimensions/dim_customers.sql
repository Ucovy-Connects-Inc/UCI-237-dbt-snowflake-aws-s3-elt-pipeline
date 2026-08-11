with snapshot_data as (
    select * from {{ ref('customers_snapshot') }}
)

select
    md5(concat(customer_id::string, '|', dbt_valid_from::string)) as customer_key,
    customer_id,
    first_name,
    last_name,
    concat_ws(' ', first_name, last_name) as customer_name,
    email,
    city,
    state,
    customer_status,
    created_at,
    updated_at,
    dbt_valid_from as valid_from,
    dbt_valid_to as valid_to,
    iff(dbt_valid_to is null, true, false) as is_current
from snapshot_data
