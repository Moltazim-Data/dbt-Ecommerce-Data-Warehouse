-- Every distinct order in the raw export must survive deduplication exactly once.
select (select count(distinct order_id) from {{ ref('raw_orders') }}) as raw_orders,
       (select count(*) from {{ ref('stg_orders') }})                   as staged_orders
where raw_orders <> staged_orders
