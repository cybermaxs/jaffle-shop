with

source as (

    select * from {{ source('ecom', 'raw_orders') }}

),

exchange_rates as (

    select year, eur_rate from {{ ref('exchange_rates') }} where currency = 'USD'

),

renamed as (

    select
        s.id          as order_id,
        s.customer    as customer_id,
        s.store_id    as location_id,
        s.subtotal    as subtotal_cents,
        s.tax_paid    as tax_paid_cents,
        s.order_total as order_total_cents,
        round({{ cents_to_dollars('s.subtotal', 4) }}    * e.eur_rate, 2) as subtotal_eur,
        round({{ cents_to_dollars('s.tax_paid', 4) }}    * e.eur_rate, 2) as tax_paid_eur,
        round({{ cents_to_dollars('s.order_total', 4) }} * e.eur_rate, 2) as order_total_eur,
        s.ordered_at
    from source s
    left join exchange_rates e on year(s.ordered_at) = e.year

)

select * from renamed
