{{ config(materialized='table') }}

select
    d.date_day,
    d.year,
    d.month,
    d.month_name,
    d.week_of_year,
    d.is_weekend,
    count(o.order_id)                   as order_count,
    coalesce(sum(o.order_total_eur), 0) as daily_revenue_eur
from {{ ref('dim_date') }} d
left join {{ ref('orders') }} o
    on cast(o.ordered_at as date) = d.date_day
where d.date_day <= current_date
group by 1, 2, 3, 4, 5, 6
