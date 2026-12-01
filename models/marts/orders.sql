with

orders as (

    select * from {{ ref('stg_orders') }}

),

order_items_summary as (

    select * from {{ ref('int_order_items_summary') }}

),

final as (

    select
        orders.*,
        order_items_summary.count_order_items,
        order_items_summary.order_items_subtotal_cents,
        row_number() over (
            partition by orders.customer_id
            order by orders.ordered_at asc, orders.order_id asc
        ) as customer_order_number
    from orders
    left join order_items_summary using (order_id)

)

select
    *,
    customer_order_number = 1 as is_first_order
from final
