with source as (
    select * from {{ ref('raw_customers') }}
)
select
    customer_id,
    lower(trim(email))                                             as email,
    first_name,
    city,
    case lower(trim(country))
        when 'austria' then 'AT' when 'österreich' then 'AT'
        when 'germany' then 'DE' when 'deutschland' then 'DE'
        else upper(trim(country))
    end                                                            as country_code,
    cast(created_at as date)                                       as created_date,
    lower(trim(coalesce(marketing_opt_in, ''))) in ('yes', '1', 'true') as has_marketing_opt_in
from source
