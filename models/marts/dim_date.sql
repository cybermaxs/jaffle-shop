{{ config(materialized='table') }}

with date_spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2016-01-01' as date)",
        end_date=dbt.dateadd('year', 1, 'current_date')
    ) }}

),

final as (

    select
        cast(date_day as date)                          as date_day,
        extract(year    from date_day)                  as year,
        extract(quarter from date_day)                  as quarter,
        extract(month   from date_day)                  as month,
        monthname(date_day)                             as month_name,
        extract(week    from date_day)                  as week_of_year,
        dayname(date_day)                               as day_name,
        left(dayname(date_day), 3) in ('Sat', 'Sun')    as is_weekend
    from date_spine

)

select * from final
