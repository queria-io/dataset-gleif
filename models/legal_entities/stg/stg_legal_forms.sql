{# 法的形態の一覧を、名前ごとの行にする #}

with forms as (
    select *, unnest(names) as n
    from {{ ref('raw_entity_legal_forms') }}
)

select
    code as legal_form_code,
    n.languageCode as name_language_code,
    n.localName as name,
    n.transliteratedName as transliterated_name,
    countryCode as country_code,
    subdivisionCode as region_code,
    dateCreated as created_date,
    status = 'ACTV' as is_active
from forms
