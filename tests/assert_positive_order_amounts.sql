-- Retourne les commandes dont le total est négatif.
-- Un résultat vide = test OK.
select
    order_id,
    order_total_cents
from {{ ref('stg_orders') }}
where order_total_cents < 0
