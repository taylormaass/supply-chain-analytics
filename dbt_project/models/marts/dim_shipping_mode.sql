-- Shipping mode dimension: one row per shipping mode, with a speed rank for sorting in reports.

select
    shipping_mode,
    case shipping_mode
        when 'Same Day'       then 1
        when 'First Class'    then 2
        when 'Second Class'   then 3
        when 'Standard Class' then 4
    end                                  as speed_rank,
    shipping_mode != 'Standard Class'    as is_expedited,
    max(days_shipping_scheduled)         as scheduled_days
from {{ ref('stg_orders') }}
group by shipping_mode