with paid as (
    select customer_id,
           count(*)                     as paid_orders,
           min(order_date)              as first_order_date,
           max(order_date)              as last_order_date,
           sum(net_product_revenue_eur) as lifetime_revenue_eur,
           sum(gross_margin_eur)        as lifetime_margin_eur,
           arg_min(channel, created_at_utc) as first_order_channel
    from {{ ref('fct_orders') }}
    where is_revenue_order
    group by customer_id
)
select
    c.customer_id,
    c.email,
    c.first_name,
    c.city,
    c.country_code,
    c.created_date,
    c.has_marketing_opt_in,
    coalesce(p.paid_orders, 0)                                 as paid_orders,
    p.first_order_date,
    p.last_order_date,
    date_trunc('month', p.first_order_date)::date              as cohort_month,
    p.first_order_channel,
    coalesce(p.lifetime_revenue_eur, 0)                        as lifetime_revenue_eur,
    coalesce(p.lifetime_margin_eur, 0)                         as lifetime_margin_eur,
    date '2026-10-31' - p.last_order_date                      as days_since_last_order,
    case
        when p.paid_orders is null                                          then 'No purchase'
        when p.lifetime_revenue_eur >= 500 or p.paid_orders >= 4            then 'VIP'
        when date '2026-10-31' - p.last_order_date > 180                    then 'Lapsed'
        when p.paid_orders >= 2                                             then 'Repeat'
        else 'One-time'
    end                                                        as segment
from {{ ref('stg_customers') }} c
left join paid p using (customer_id)
