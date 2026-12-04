-- Fact table: one row per order line.
-- Keys link to each dimension; measures cover sales, profit, and delivery performance.

select
    -- keys
    order_item_id,
    order_id,
    customer_id,
    product_id,
    shipping_mode,
    md5(concat_ws('|', market, order_region, order_country, order_state, order_city)) as geography_key,
    cast(strftime(order_ts, '%Y%m%d') as integer) as order_date_key,
    cast(strftime(ship_ts,  '%Y%m%d') as integer) as ship_date_key,

    -- order attributes
    order_ts,
    ship_ts,
    order_status,
    delivery_status,
    payment_type,

    -- financial measures
    quantity,
    unit_price,
    gross_sales,
    discount_amount,
    discount_rate,
    net_sales,
    profit,

    -- delivery measures
    days_shipping_scheduled,
    days_shipping_actual,
    days_late,
    is_late,
    is_shipping_canceled

from {{ ref('stg_orders') }}