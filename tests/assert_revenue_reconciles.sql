-- Monthly KPI revenue must add up to the revenue in fct_orders.
select round((select sum(revenue_eur) from {{ ref('mart_monthly_kpis') }}), 2) as kpi_revenue,
       round((select sum(net_product_revenue_eur) from {{ ref('fct_orders') }} where is_revenue_order), 2) as order_revenue
where kpi_revenue <> order_revenue
