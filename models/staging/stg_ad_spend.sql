select
    strptime(date, '%d.%m.%Y')::date  as spend_date,
    lower(channel)                    as channel,
    {{ parse_eur('spend_eur') }}      as spend_eur,
    impressions,
    clicks
from {{ ref('raw_ad_spend') }}
