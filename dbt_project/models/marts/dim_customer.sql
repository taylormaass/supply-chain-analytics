-- Customer dimension: one row per customer. No PII (names, emails, addresses removed in staging).

select
    customer_id,
    any_value(customer_segment) as customer_segment,
    any_value(customer_city)    as customer_city,
    any_value(customer_state)   as customer_state,
    any_value(customer_country) as customer_country
from {{ ref('stg_orders') }}
group by customer_id