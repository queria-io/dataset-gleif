-- 個人事業主の名前・番号・番地・郵便番号を載せない。縦に並べた表にも行が無い
select lei
from {{ ref('entities') }}
where entity_category = 'SOLE_PROPRIETOR'
    and coalesce(name, registration_number, legal_address, legal_address_street_number, legal_address_postal_code, headquarters_address, headquarters_address_street_number, headquarters_address_postal_code) is not null
union all
select lei
from (
    select lei from {{ ref('other_names') }}
    union all
    select lei from {{ ref('other_addresses') }}
    union all
    select lei from {{ ref('registration_numbers') }}
)
inner join {{ ref('entities') }} using (lei)
where entity_category = 'SOLE_PROPRIETOR'
