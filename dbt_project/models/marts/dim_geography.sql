-- Geography dimension: one row per order destination (market > region > country > state > city).
-- geography_key is a hash of the location fields; the same formula is used in fact_order_lines.

select distinct
    md5(concat_ws('|', market, order_region, order_country, order_state, order_city)) as geography_key,
    market,
    order_region,
    order_country,
    order_state,
    order_city
from {{ ref('stg_orders') }}