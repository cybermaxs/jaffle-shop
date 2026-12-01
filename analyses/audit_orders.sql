{#
    la version dev de `orders` contient-elle exactement les
    mêmes données que la version de production, hors colonnes ajoutées ?
#}

{% set old_query %}
    select * from JAFFLE_SHOP.DBT_GITHUB_PROD.orders
{% endset %}

{% set new_query %}
    select * exclude (customer_order_number, is_first_order)
    from {{ ref('orders') }}
{% endset %}

{{ audit_helper.compare_queries(
    a_query=old_query,
    b_query=new_query,
    primary_key='order_id'
) }}
