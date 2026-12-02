with activity as (
    select distinct c.customer_id, c.cohort_month, o.order_month,
           datediff('month', c.cohort_month, o.order_month) as months_since_first
    from {{ ref('dim_customers') }} c
    join {{ ref('fct_orders') }} o using (customer_id)
    where o.is_revenue_order and c.cohort_month is not null
),
cohort_size as (
    select cohort_month, count(*) as customers from {{ ref('dim_customers') }}
    where cohort_month is not null group by 1
)
select
    a.cohort_month,
    a.months_since_first,
    count(distinct a.customer_id)                                   as active_customers,
    s.customers                                                     as cohort_customers,
    round(count(distinct a.customer_id) / s.customers, 3)           as retention_rate
from activity a
join cohort_size s using (cohort_month)
group by 1, 2, 4
order by 1, 2
