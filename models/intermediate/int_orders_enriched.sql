with lines as (
    select order_id,
           sum(quantity)         as items,
           sum(line_revenue_eur) as gross_product_revenue_eur,
           sum(line_cost_eur)    as product_cost_eur
    from {{ ref('int_order_lines') }}
    group by order_id
),
orders as (
    select
        o.*,
        l.items,
        l.gross_product_revenue_eur,
        l.product_cost_eur,
        case o.discount_code when 'WELCOME10' then 0.10 when 'BLACKFRIDAY' then 0.20 else 0 end as discount_rate
    from {{ ref('stg_orders') }} o
    join lines l using (order_id)
)
select
    *,
    round(gross_product_revenue_eur * (1 - discount_rate), 2)                       as net_product_revenue_eur,
    order_status = 'paid'                                                           as is_revenue_order,
    case when order_status = 'paid' then
        row_number() over (partition by customer_id, order_status = 'paid' order by created_at_utc)
    end                                                                              as paid_order_number
from orders
