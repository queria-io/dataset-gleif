{# 商号変更・合併・解散などの出来事を縦に並べる。個人事業主は、根拠の書類への参照を空にする #}

with events as (
    select
        LEI as lei,
        "Entity.EntityCategory" = 'SOLE_PROPRIETOR' as is_individual,
        {{ unnest_repeated("Entity.LegalEntityEvents.LegalEntityEvent", {
            "event_type": ".LegalEntityEventType", "event_status": ".event_status", "event_group_type": ".group_type",
            "effective_date": ".LegalEntityEventEffectiveDate", "recorded_at": ".LegalEntityEventRecordedDate",
            "validation_documents": ".ValidationDocuments", "validation_reference": ".ValidationReference"
        }) }} as e
    from {{ ref('raw_lei2') }}
    where "Entity.LegalEntityEvents.LegalEntityEvent.1.LegalEntityEventType" is not null
)

select
    lei,
    e.event_type,
    e.event_status,
    e.event_group_type,
    cast(left(e.effective_date, 10) as date) as effective_date,
    cast(e.recorded_at as timestamptz) as recorded_at,
    e.validation_documents,
    case when not is_individual then e.validation_reference end as validation_reference
from events
where e.event_type is not null
