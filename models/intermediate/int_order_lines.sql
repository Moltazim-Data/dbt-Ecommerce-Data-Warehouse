select
    i.order_id,
    i.sku,
    p.category,
    i.quantity,
    i.unit_price_eur,
    i.line_revenue_eur,
    i.quantity * p.unit_cost_eur as line_cost_eur
from {{ ref('stg_order_items') }} i
left join {{ ref('stg_products') }} p using (sku)
