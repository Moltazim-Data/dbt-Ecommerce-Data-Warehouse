with source as (
    select * from {{ ref('raw_orders') }}
),
deduplicated as (     -- the shop export contains duplicated rows
    select *, row_number() over (partition by order_id order by created_at) as row_num
    from source
)
select
    order_id,
    customer_id,
    cast(created_at as timestamptz)                                          as created_at_utc,
    cast(timezone('{{ var("reporting_tz") }}', cast(created_at as timestamptz)) as date) as order_date,
    lower(trim(status))                                                      as order_status,
    coalesce(nullif(trim(utm_source), ''), 'unknown')                        as utm_source,
    {{ parse_eur('shipping_fee') }}                                          as shipping_fee_eur,
    nullif(trim(discount_code), '')                                          as discount_code
from deduplicated
where row_num = 1
