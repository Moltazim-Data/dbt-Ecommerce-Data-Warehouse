select
    sku,
    product_name,
    category,
    {{ parse_eur('list_price') }}  as list_price_eur,
    cast(unit_cost as decimal(12, 2)) as unit_cost_eur
from {{ ref('raw_products') }}
