{# LEI の登録内容の型付けと列名の付け替え。個人事業主は、名前・番号・番地を空にする #}

{% set individual %}("Entity.EntityCategory" = 'SOLE_PROPRIETOR'){% endset %}

select
    LEI as lei,
    case when not {{ individual }} then "Entity.LegalName" end as name,
    "Entity.LegalName.xmllang" as name_language_code,
    "Entity.LegalJurisdiction" as jurisdiction_code,
    "Entity.EntityCategory" as entity_category,
    "Entity.EntitySubCategory" as entity_subcategory,
    nullif("Entity.EntityStatus", 'NULL') as entity_status,
    "Entity.LegalForm.EntityLegalFormCode" as legal_form_code,
    "Entity.LegalForm.OtherLegalForm" as other_legal_form,
    -- 西暦 1 年は、設立日が分からないことを表す
    case when "Entity.EntityCreationDate" not like '0001-%' then {{ local_date("Entity.EntityCreationDate") }} end as creation_date,
    {{ address_columns("Entity.LegalAddress", "legal", individual) }},
    {{ address_columns("Entity.HeadquartersAddress", "headquarters", individual) }},
    "Entity.RegistrationAuthority.RegistrationAuthorityID" as registration_authority_code,
    "Entity.RegistrationAuthority.OtherRegistrationAuthorityID" as other_registration_authority,
    case when not {{ individual }} then {{ registered_number('"Entity.RegistrationAuthority.RegistrationAuthorityEntityID"') }} end as registration_number,
    "Registration.RegistrationStatus" as registration_status,
    cast("Registration.InitialRegistrationDate" as timestamptz) as initial_registered_at,
    cast("Registration.LastUpdateDate" as timestamptz) as last_updated_at,
    cast("Registration.NextRenewalDate" as timestamptz) as next_renewal_at,
    "Registration.ManagingLOU" as managing_lei_issuer,
    "Registration.ValidationSources" as validation_level,
    ConformityFlag as conformity
from {{ ref('raw_lei2') }}
