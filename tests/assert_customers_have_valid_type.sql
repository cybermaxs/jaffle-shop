select customer_id, customer_type
from {{ ref('customers') }}
where customer_type not in ('new', 'returning')
