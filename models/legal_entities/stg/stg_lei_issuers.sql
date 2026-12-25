{# LEI の発行機関の一覧の列名の付け替え #}

select
    lei,
    name,
    marketingName as marketing_name,
    cast(accreditationDate at time zone 'UTC' as date) as accreditation_date,
    website as website_url
from {{ ref('raw_lei_issuers') }}
