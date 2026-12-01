-- Exercice refactoring : une ligne par article vendu, avec sa famille,
-- son prix et le coût de ses fournitures (le CTE LIGNES du script legacy).

with

order_items as (

    select * from {{ ref('stg_order_items') }}

),

products as (

    select * from {{ ref('stg_products') }}

),

supplies_cost as (

    select
        product_id,
        sum(cost_cents) as supply_cost_cents
    from {{ ref('stg_supplies') }}
    group by 1

)

select
    order_items.order_item_id,
    order_items.order_id,
    order_items.product_id,
    products.product_name,
    case products.product_type
        when 'jaffle'   then 'FOOD'
        when 'beverage' then 'DRINK'
        else 'AUTRE'
    end                                          as product_family,
    products.price_cents,
    coalesce(supplies_cost.supply_cost_cents, 0) as supply_cost_cents
from order_items
inner join products using (product_id)
left join supplies_cost using (product_id)
