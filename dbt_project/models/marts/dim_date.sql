-- Date dimension: one row per day covering the full order and ship date range.

with bounds as (
    select
        min(order_ts)::date                         as start_date,
        greatest(max(order_ts), max(ship_ts))::date as end_date
    from {{ ref('stg_orders') }}
),

spine as (
    select unnest(generate_series(start_date::timestamp, end_date::timestamp, interval 1 day))::date as date_day
    from bounds
)

select
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    date_day,
    year(date_day)                                as year,
    quarter(date_day)                             as quarter,
    month(date_day)                               as month,
    monthname(date_day)                           as month_name,
    strftime(date_day, '%Y-%m')                   as year_month,
    date_trunc('month', date_day)::date           as month_start,
    dayname(date_day)                             as day_name,
    dayofweek(date_day) in (0, 6)                 as is_weekend
from spine