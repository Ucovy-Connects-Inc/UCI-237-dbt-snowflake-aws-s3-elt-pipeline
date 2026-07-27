select
    md5(product_id::string) as product_key,
    product_id,
    product_name,
    category,
    unit_price,
    iff(active_flag = 'Y', true, false) as is_active,
    created_at,
    updated_at
from {{ ref('stg_products') }}
