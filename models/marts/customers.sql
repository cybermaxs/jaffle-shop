{{ config(
    materialized='table',
    post_hook="{% if target.name == 'prod' %}grant select on {{ this }} to role DBT_ROLE{% endif %}"
) }}

with

customers as (

    select * from {{ ref('stg_customers') }}

),

orders_summary as (

    select
        customer_id,
        count(order_id)                 as count_lifetime_orders,
        min(ordered_at)                 as first_ordered_at,
        max(ordered_at)                 as last_ordered_at,
        sum(order_total_cents) / 100.0  as lifetime_spend
    from {{ ref('orders') }}
    group by 1

)

select
    {{ dbt_utils.generate_surrogate_key(['customers.customer_id']) }} as customer_key,
    customers.*,
    coalesce(orders_summary.count_lifetime_orders, 0) as count_lifetime_orders,
    orders_summary.first_ordered_at,
    orders_summary.last_ordered_at,
    coalesce(orders_summary.lifetime_spend, 0)        as lifetime_spend,
    case
        when orders_summary.count_lifetime_orders > 1 then 'returning'
        else 'new'
    end as customer_type,
    case
        when coalesce(orders_summary.count_lifetime_orders, 0) = 0 then 'inactif'
        when orders_summary.count_lifetime_orders < 10 then 'occasionnel'
        else 'fidele'
    end as customer_segment
from customers
left join orders_summary using (customer_id)
