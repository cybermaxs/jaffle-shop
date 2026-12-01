select *
from {{ ref('orders') }}
where ordered_at >= '{{ var("start_date") }}'

{% if target.name == 'dev' %}
limit 100
{% endif %}
