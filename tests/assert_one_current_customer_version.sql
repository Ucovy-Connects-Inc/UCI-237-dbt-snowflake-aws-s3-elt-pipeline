-- Each natural customer must have no more than one current SCD2 row.
select
    customer_id,
    count(*) as current_version_count
from {{ ref('dim_customers') }}
where is_current = true
group by customer_id
having count(*) > 1
