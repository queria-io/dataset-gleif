{# LEI どうしの関係 #}

select
    *,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'rr') as source_sha256
from {{ ref('stg_relationships') }}
order by lei, relationship_type, related_lei
