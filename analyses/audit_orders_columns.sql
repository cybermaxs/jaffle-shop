{#
    quelles colonnes diffèrent entre la prod et le dev ?
#}

{% set prod_orders = api.Relation.create(
    database='JAFFLE_SHOP', schema='DBT_GITHUB_PROD', identifier='orders'
) %}

{{ audit_helper.compare_relation_columns(
    a_relation=prod_orders,
    b_relation=ref('orders')
) }}
