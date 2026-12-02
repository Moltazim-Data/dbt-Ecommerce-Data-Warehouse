with spend as (
    select * from {{ ref('stg_ad_spend') }}
),
attributed as (   -- last-click attribution via utm_source of the order
    select order_date as spend_date,
           channel,
           count(*)                                   as orders,
           count(*) filter (where is_first_order)     as new_customers,
           sum(net_product_revenue_eur)               as revenue_eur
    from {{ ref('fct_orders') }}
    where is_revenue_order and channel in ('meta', 'google', 'tiktok')
    group by 1, 2
)
select
    s.spend_date,
    s.channel,
    s.spend_eur,
    s.impressions,
    s.clicks,
    coalesce(a.orders, 0)                                    as orders,
    coalesce(a.new_customers, 0)                             as new_customers,
    coalesce(a.revenue_eur, 0)                               as revenue_eur,
    round(s.clicks / nullif(s.impressions, 0), 4)            as ctr,
    round(s.spend_eur / nullif(s.clicks, 0), 2)              as cpc_eur
from spend s
left join attributed a using (spend_date, channel)
