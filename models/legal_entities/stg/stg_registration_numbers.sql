{# 登録機関と、LEI の発行機関が確認に使った機関の番号を縦に並べる。個人事業主は除く #}

with numbers as (
    select
        LEI as lei,
        "Entity.LegalJurisdiction" as jurisdiction_code,
        unnest([
            {
                'usage': 'registration',
                'authority_code': "Entity.RegistrationAuthority.RegistrationAuthorityID",
                'number': "Entity.RegistrationAuthority.RegistrationAuthorityEntityID"
            },
            {
                'usage': 'validation',
                'authority_code': "Registration.ValidationAuthority.ValidationAuthorityID",
                'number': "Registration.ValidationAuthority.ValidationAuthorityEntityID"
            }
            {%- for i in range(1, 6) %},
            {
                'usage': 'validation',
                'authority_code': "Registration.OtherValidationAuthorities.OtherValidationAuthority.{{ i }}.ValidationAuthorityID",
                'number': "Registration.OtherValidationAuthorities.OtherValidationAuthority.{{ i }}.ValidationAuthorityEntityID"
            }
            {%- endfor %}
        ], recursive := true)
    from {{ ref('raw_lei2') }}
    where "Entity.EntityCategory" <> 'SOLE_PROPRIETOR'
)

select
    lei,
    authority_code as registration_authority_code,
    {{ registered_number('number') }} as registration_number,
    usage = 'registration' as is_registration_authority,
    {{ legal_entity_number('authority_code', 'number', 'jurisdiction_code') }} as legal_entity_number
from numbers
where {{ registered_number('number') }} is not null
