with

order_items as (

    select * from {{ ref('stg_order_items') }}

),

products as (

    select * from {{ ref('stg_products') }}

)

select
    order_items.order_id,
    count(order_items.order_item_id) as count_order_items,
    sum(products.price_cents)        as order_items_subtotal_cents
from order_items
left join products using (product_id)
group by 1
