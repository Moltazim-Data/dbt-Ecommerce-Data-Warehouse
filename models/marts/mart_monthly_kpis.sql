with o as (
    select order_month,
           count(*)                                                    as all_orders,
           count(*) filter (where is_revenue_order)                     as paid_orders,
           count(*) filter (where order_status = 'refunded')            as refunded_orders,
           count(*) filter (where is_first_order)                       as new_customers,
           sum(net_product_revenue_eur) filter (where is_revenue_order) as revenue_eur,
           sum(gross_margin_eur)                                        as gross_margin_eur
    from {{ ref('fct_orders') }}
    group by order_month
),
m as (
    select date_trunc('month', spend_date)::date as order_month, sum(spend_eur) as ad_spend_eur
    from {{ ref('fct_marketing_daily') }}
    group by 1
)
select
    o.order_month,
    o.paid_orders,
    o.revenue_eur,
    round(o.revenue_eur / nullif(o.paid_orders, 0), 2)              as avg_order_value_eur,
    round(o.gross_margin_eur / nullif(o.revenue_eur, 0), 3)         as gross_margin_rate,
    o.new_customers,
    round(1 - o.new_customers / nullif(o.paid_orders, 0), 3)        as returning_order_share,
    round(o.refunded_orders / nullif(o.all_orders, 0), 3)           as refund_rate,
    m.ad_spend_eur,
    round(o.revenue_eur / nullif(m.ad_spend_eur, 0), 2)             as marketing_efficiency_ratio,
    round(m.ad_spend_eur / nullif(o.new_customers, 0), 2)           as blended_cac_eur
from o
left join m using (order_month)
order by o.order_month
