{# 親会社を届け出ない理由 #}

select
    *,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'repex') as source_sha256
from {{ ref('stg_reporting_exceptions') }}
where reason is not null
order by lei, parent_type, reason
