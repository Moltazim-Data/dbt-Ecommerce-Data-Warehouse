-- Ad spend in the mart must equal the raw export (no rows lost or duplicated by joins).
select round((select sum(spend_eur) from {{ ref('fct_marketing_daily') }}), 2) as mart_spend,
       round((select sum({{ parse_eur('spend_eur') }}) from {{ ref('raw_ad_spend') }}), 2) as raw_spend
where mart_spend <> raw_spend
