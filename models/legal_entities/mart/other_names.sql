{# 正式名のほかの名前（旧名・屋号・別の言語・ローマ字） #}

select
    distinct *,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'lei2') as source_sha256
from {{ ref('stg_other_names') }}
order by lei, name_type, name_language_code, name
