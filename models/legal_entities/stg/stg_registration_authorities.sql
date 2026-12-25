{# 登録機関の一覧の列名の付け替え #}

select
    code as registration_authority_code,
    internationalName as register_name,
    localName as register_local_name,
    internationalOrganizationName as organization_name,
    localOrganizationName as organization_local_name,
    list_filter(list_transform(jurisdictions, lambda j: j.countryCode), lambda c: c is not null) as country_codes,
    website as website_url
from {{ ref('raw_registration_authorities') }}
