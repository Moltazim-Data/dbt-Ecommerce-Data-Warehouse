select
    order_id,
    sku,
    quantity,
    {{ parse_eur('unit_price') }}            as unit_price_eur,
    quantity * {{ parse_eur('unit_price') }} as line_revenue_eur
from {{ ref('raw_order_items') }}
