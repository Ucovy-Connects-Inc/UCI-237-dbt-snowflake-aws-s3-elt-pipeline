-- The test passes when this query returns zero rows.
select *
from {{ ref('fct_orders') }}
where order_amount < 0
   or quantity <= 0
   or unit_price < 0
