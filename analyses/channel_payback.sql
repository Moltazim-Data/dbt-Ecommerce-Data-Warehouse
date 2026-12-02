-- Ad hoc analysis (compiled with `dbt compile`, not materialised):
-- how much margin do customers from each paid channel bring, compared with what it cost to win them?
with acquired as (
    select first_order_channel as channel, count(*) as customers, sum(lifetime_margin_eur) as margin_eur
    from {{ ref('dim_customers') }}
    where first_order_channel in ('meta', 'google', 'tiktok')
    group by 1
),
cost as (
    select channel, sum(spend_eur) as spend_eur from {{ ref('fct_marketing_daily') }} group by 1
)
select a.channel, a.customers, round(c.spend_eur / a.customers, 2) as cac_eur,
       round(a.margin_eur / a.customers, 2) as margin_per_customer_eur,
       round(a.margin_eur / c.spend_eur, 2) as margin_to_spend
from acquired a join cost c using (channel)
order by margin_to_spend desc
