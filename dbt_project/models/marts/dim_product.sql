-- Product dimension: one row per product.

select
    product_id,
    any_value(product_name)    as product_name,
    any_value(category_name)   as category_name,
    any_value(department_name) as department_name
from {{ ref('stg_orders') }}
group by product_id