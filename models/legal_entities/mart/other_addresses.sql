{# 別の言語やローマ字で書いた住所 #}

select
    *,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'lei2') as source_sha256
from {{ ref('stg_other_addresses') }}
order by lei, address_type, address_language_code
