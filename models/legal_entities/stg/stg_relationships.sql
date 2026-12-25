{# LEI どうしの関係の型付け。番号の付いた期間を、期間の種類ごとの列にする。同じ種類が 2 つあるときは終わりの新しいもの #}

select
    "Relationship.StartNode.NodeID" as lei,
    "Relationship.RelationshipType" as relationship_type,
    "Relationship.EndNode.NodeID" as related_lei,
    nullif("Relationship.RelationshipStatus", 'NULL') as relationship_status,
    {%- for name, type in [("relationship", "RELATIONSHIP_PERIOD"), ("accounting_period", "ACCOUNTING_PERIOD"), ("document_filing", "DOCUMENT_FILING_PERIOD")] %}
    cast(left({{ period(type, "start") }}, 10) as date) as {{ name }}_start_date,
    cast(left({{ period(type, "end") }}, 10) as date) as {{ name }}_end_date,
    {%- endfor %}
    "Relationship.Qualifiers.1.QualifierCategory" as accounting_standard,
    cast("Relationship.Quantifiers.1.QuantifierAmount" as double) as consolidation_percentage,
    "Registration.RegistrationStatus" as registration_status,
    cast("Registration.InitialRegistrationDate" as timestamptz) as initial_registered_at,
    cast("Registration.LastUpdateDate" as timestamptz) as last_updated_at,
    cast("Registration.NextRenewalDate" as timestamptz) as next_renewal_at,
    "Registration.ManagingLOU" as managing_lei_issuer,
    "Registration.ValidationSources" as validation_level,
    "Registration.ValidationDocuments" as validation_documents,
    "Registration.ValidationReference" as validation_reference
from {{ ref('raw_rr') }}
