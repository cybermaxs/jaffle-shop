{% set product_types = ["jaffle", "beverage"] %}

with order_items as (

    select
        oi.order_id,
        p.product_type
    from {{ ref('stg_order_items') }} oi
    left join {{ ref('stg_products') }} p on oi.product_id = p.product_id

)

select
    order_id,
    {% for product_type in product_types %}
    sum(case when product_type = '{{ product_type }}' then 1 else 0 end) as {{ product_type }}_count,
    {% endfor %}
    count(*) as total_items
from order_items
group by 1
