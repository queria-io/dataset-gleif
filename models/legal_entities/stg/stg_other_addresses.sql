{# 別の言語やローマ字で書いた住所を縦に並べる。個人事業主は除く #}

{% set fields = {
    "address_type": ".type", "language_code": ".xmllang", "line": ".FirstAddressLine",
    "line_1": ".AdditionalAddressLine.1", "line_2": ".AdditionalAddressLine.2", "line_3": ".AdditionalAddressLine.3",
    "number": ".AddressNumber", "number_within_building": ".AddressNumberWithinBuilding", "mail_routing": ".MailRouting",
    "city": ".City", "region_code": ".Region", "country_code": ".Country", "postal_code": ".PostalCode"
} %}

with addresses as (
    select LEI as lei, {{ unnest_repeated("Entity.OtherAddresses.OtherAddress", fields) }} as a
    from {{ ref('raw_lei2') }}
    where "Entity.EntityCategory" <> 'SOLE_PROPRIETOR' and "Entity.OtherAddresses.OtherAddress.1.type" is not null
    union all
    select LEI as lei, {{ unnest_repeated("Entity.TransliteratedOtherAddresses.TransliteratedOtherAddress", fields) }} as a
    from {{ ref('raw_lei2') }}
    where "Entity.EntityCategory" <> 'SOLE_PROPRIETOR' and "Entity.TransliteratedOtherAddresses.TransliteratedOtherAddress.1.type" is not null
)

select
    lei,
    a.address_type,
    a.language_code as address_language_code,
    concat_ws(', ', a.line, a.line_1, a.line_2, a.line_3) as address,
    a.number as address_street_number,
    a.number_within_building as address_building_number,
    a.mail_routing as address_mail_routing,
    a.city as address_city,
    a.region_code as address_region_code,
    a.country_code as address_country_code,
    a.postal_code as address_postal_code
from addresses
where a.address_type is not null
