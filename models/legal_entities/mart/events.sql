{# 商号変更・合併・解散などの出来事 #}

select
    distinct *,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'lei2') as source_sha256
from {{ ref('stg_events') }}
order by lei, effective_date, event_type
