{# 合併などで登録を引き継いだ法人 #}

select
    distinct *,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'lei2') as source_sha256
from {{ ref('stg_successors') }}
order by lei, successor_lei, successor_name
