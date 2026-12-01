{#
    Exercice refactoring — remplace `labs/legacy/rapport_magasins_legacy.sql`.
    Le contrat de sortie ne change pas : mêmes colonnes, même ordre, mêmes
    noms, car l'Excel de la Direction lit cette table.
#}

with

orders as (

    select * from {{ ref('stg_orders') }}
    where ordered_at >= '{{ var("start_date") }}'

),

locations as (

    select * from {{ ref('stg_locations') }}

),

customers as (

    select customer_id, first_ordered_at from {{ ref('customers') }}

),

order_items as (

    select * from {{ ref('int_order_items_enriched') }}

),

orders_enriched as (

    select
        orders.order_id,
        orders.customer_id,
        orders.location_id,
        locations.location_name,
        locations.opened_at                                      as location_opened_at,
        {{ dbt.date_trunc('month', 'orders.ordered_at') }}       as mois,
        {{ dbt.date_trunc('month', 'customers.first_ordered_at') }} as first_order_month,
        orders.subtotal_cents,
        orders.tax_paid_cents,
        orders.order_total_cents,
        round(orders.subtotal_cents / 100.0 * locations.tax_rate, 2) as expected_tax
    from orders
    inner join locations using (location_id)
    left join customers using (customer_id)

),

monthly_orders as (

    select
        location_id,
        location_name,
        location_opened_at,
        mois,
        count(order_id)                                         as nb_commandes,
        count(distinct customer_id)                             as nb_clients,
        count(distinct case
            when first_order_month = mois then customer_id
        end)                                                    as nb_nouveaux_clients,
        sum(subtotal_cents) / 100.0                             as ca_ht,
        sum(tax_paid_cents) / 100.0                             as tva,
        sum(order_total_cents) / 100.0                          as ca_ttc,
        sum(tax_paid_cents) / 100.0 - sum(expected_tax)         as ecart_tva
    from orders_enriched
    group by 1, 2, 3, 4

),

monthly_items as (

    select
        orders_enriched.location_id,
        orders_enriched.mois,
        count(case when order_items.product_family = 'FOOD'  then 1 end) as nb_articles_food,
        count(case when order_items.product_family = 'DRINK' then 1 end) as nb_articles_drink,
        sum(case when order_items.product_family = 'FOOD'
                 then order_items.price_cents else 0 end) / 100.0          as ca_food,
        sum(case when order_items.product_family = 'DRINK'
                 then order_items.price_cents else 0 end) / 100.0          as ca_drink,
        sum(order_items.supply_cost_cents) / 100.0                         as cout_fournitures
    from order_items
    inner join orders_enriched using (order_id)
    group by 1, 2

),

product_sales as (

    select
        orders_enriched.location_id,
        orders_enriched.mois,
        order_items.product_name,
        count(*) as nb_vendus
    from order_items
    inner join orders_enriched using (order_id)
    group by 1, 2, 3

),

top_products as (

    select
        location_id,
        mois,
        product_name as top_produit,
        nb_vendus    as top_produit_nb
    from product_sales
    qualify row_number() over (
        partition by location_id, mois
        order by nb_vendus desc, product_name
    ) = 1

),

joined as (

    select
        monthly_orders.*,
        coalesce(monthly_items.nb_articles_food, 0)  as nb_articles_food,
        coalesce(monthly_items.nb_articles_drink, 0) as nb_articles_drink,
        coalesce(monthly_items.ca_food, 0)           as ca_food,
        coalesce(monthly_items.ca_drink, 0)          as ca_drink,
        coalesce(monthly_items.cout_fournitures, 0)  as cout_fournitures,
        top_products.top_produit,
        top_products.top_produit_nb,
        lag(monthly_orders.ca_ttc) over (
            partition by monthly_orders.location_id
            order by monthly_orders.mois
        )                                            as ca_ttc_mois_precedent_brut
    from monthly_orders
    left join monthly_items using (location_id, mois)
    left join top_products using (location_id, mois)

)

select
    location_name                                                   as magasin,
    location_id                                                     as id_magasin,
    mois,
    {{ dbt.datediff('location_opened_at', 'mois', 'day') }}         as anciennete_jours,
    nb_commandes,
    nb_clients,
    nb_nouveaux_clients,
    nb_clients - nb_nouveaux_clients                                as nb_clients_recurrents,
    sum(nb_nouveaux_clients) over (
        partition by location_id order by mois
        rows between unbounded preceding and current row
    )                                                               as nb_clients_cumule,
    round(ca_ht, 2)                                                 as ca_ht,
    round(tva, 2)                                                   as tva,
    round(ca_ttc, 2)                                                as ca_ttc,
    {{ safe_divide('ca_ttc', 'nb_commandes') }}                     as panier_moyen,
    nb_articles_food,
    nb_articles_drink,
    round(ca_food, 2)                                               as ca_food,
    round(ca_drink, 2)                                              as ca_drink,
    {{ safe_divide('100 * ca_food', '(ca_food + ca_drink)', 1) }}   as part_food_pct,
    round(cout_fournitures, 2)                                      as cout_fournitures,
    round(ca_food + ca_drink - cout_fournitures, 2)                 as marge_brute,
    {{ safe_divide('100 * (ca_food + ca_drink - cout_fournitures)',
                   '(ca_food + ca_drink)', 1) }}                    as taux_marge_pct,
    top_produit,
    top_produit_nb,
    round(sum(ca_ttc) over (
        partition by location_id order by mois
        rows between unbounded preceding and current row
    ), 2)                                                           as ca_ttc_cumule,
    round(ca_ttc_mois_precedent_brut, 2)                            as ca_ttc_mois_precedent,
    {{ safe_divide('(ca_ttc - ca_ttc_mois_precedent_brut) * 100',
                   'ca_ttc_mois_precedent_brut', 1) }}              as evolution_pct,
    round(ecart_tva, 2)                                             as ecart_tva,
    case when abs(ecart_tva) > 1 then 'A VERIFIER' else 'OK' end    as controle_tva
from joined
