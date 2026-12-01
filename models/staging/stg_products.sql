with

source as (

    select * from {{ source('ecom', 'raw_products') }}

),

renamed as (

    select
        sku         as product_id,
        name        as product_name,
        type        as product_type,
        price       as price_cents,
        description as product_description
    from source

)

select * from renamed
