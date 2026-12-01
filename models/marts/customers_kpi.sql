with

customers as (

    select * from {{ ref('customers') }}

),

items_per_customer as (

    select
        customer_id,
        sum(count_order_items) as count_lifetime_items
    from {{ ref('orders') }}
    group by 1

)

select
    customers.customer_id,
    customers.customer_name,
    customers.count_lifetime_orders,
    customers.lifetime_spend,
    {{ safe_divide('customers.lifetime_spend', 'customers.count_lifetime_orders') }} as avg_order_value,
    {{ safe_divide('items_per_customer.count_lifetime_items', 'customers.count_lifetime_orders') }} as avg_items_per_order
from customers
left join items_per_customer using (customer_id)
