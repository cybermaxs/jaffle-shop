with

source as (

    select * from {{ source('ecom', 'raw_supplies') }}

),

renamed as (

    select
        id         as supply_id,
        sku        as product_id,
        name       as supply_name,
        cost       as cost_cents,
        perishable as is_perishable_supply
    from source

)

select * from renamed
