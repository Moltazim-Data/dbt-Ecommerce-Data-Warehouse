with sales as (
    select l.sku, sum(l.quantity) as units_sold, sum(l.line_revenue_eur) as gross_revenue_eur
    from {{ ref('int_order_lines') }} l
    join {{ ref('fct_orders') }} o using (order_id)
    where o.is_revenue_order
    group by l.sku
)
select
    p.*,
    round(1 - p.unit_cost_eur / p.list_price_eur, 3) as margin_rate,
    coalesce(s.units_sold, 0)                         as units_sold,
    coalesce(s.gross_revenue_eur, 0)                  as gross_revenue_eur
from {{ ref('stg_products') }} p
left join sales s using (sku)
