-- Silver layer: cleaned, renamed, and typed version of the raw DataCo data.
-- Grain: one row per order line (order_item_id).
-- Removed: masked/empty columns, duplicate columns, and customer PII (names, email, password, street).

with source as (
    select * from {{ source('raw', 'raw_orders') }}
),

cleaned as (
    select
        -- keys
        "Order Item Id"                   as order_item_id,
        "Order Id"                        as order_id,
        "Customer Id"                     as customer_id,
        "Product Card Id"                 as product_id,

        -- dates (stored as text in the raw data)
        strptime("order date (DateOrders)", '%m/%d/%Y %H:%M')    as order_ts,
        strptime("shipping date (DateOrders)", '%m/%d/%Y %H:%M') as ship_ts,

        -- shipping performance
        "Shipping Mode"                   as shipping_mode,
        "Delivery Status"                 as delivery_status,
        "Days for shipping (real)"        as days_shipping_actual,
        "Days for shipment (scheduled)"   as days_shipping_scheduled,
        "Days for shipping (real)" - "Days for shipment (scheduled)" as days_late,
        "Late_delivery_risk" = 1          as is_late,
        "Delivery Status" = 'Shipping canceled' as is_shipping_canceled,

        -- order details
        "Order Status"                    as order_status,
        "Type"                            as payment_type,

        -- financials
        "Order Item Product Price"        as unit_price,
        "Order Item Quantity"             as quantity,
        "Sales"                           as gross_sales,
        "Order Item Discount"             as discount_amount,
        "Order Item Discount Rate"        as discount_rate,
        "Order Item Total"                as net_sales,
        "Order Profit Per Order"          as profit,   -- despite the name, this is per order line
        "Order Item Profit Ratio"         as profit_ratio,

        -- product
        "Product Name"                    as product_name,
        "Category Name"                   as category_name,
        "Department Name"                 as department_name,

        -- customer (no PII)
        "Customer Segment"                as customer_segment,
        "Customer City"                   as customer_city,
        case when regexp_matches("Customer State", '^[0-9]+$') then null
             else "Customer State" end   as customer_state,   -- fixes zip codes in state column
        case when "Customer Country" = 'EE. UU.' then 'United States'
             else "Customer Country" end as customer_country, -- translates Spanish country name

        -- order destination
        "Market"                          as market,
        "Order Region"                    as order_region,
        "Order Country"                   as order_country,   -- Spanish names; translated in a later step
        "Order State"                     as order_state,
        "Order City"                      as order_city

    from source
)

select * from cleaned