{{ config(materialized='incremental', unique_key='order_id', on_schema_change='append_new_columns') }}

select
    order_id,
    customer_id,
    order_date,
    date_trunc('month', order_date)::date                          as order_month,
    order_status,
    utm_source                                                     as channel,
    discount_code,
    items,
    gross_product_revenue_eur,
    net_product_revenue_eur,
    product_cost_eur,
    case when is_revenue_order then net_product_revenue_eur - product_cost_eur else 0 end as gross_margin_eur,
    shipping_fee_eur,
    is_revenue_order,
    coalesce(paid_order_number = 1, false)                         as is_first_order,
    created_at_utc
from {{ ref('int_orders_enriched') }}
{% if is_incremental() %}
where created_at_utc > (select max(created_at_utc) from {{ this }})   -- only new orders on each run
{% endif %}
