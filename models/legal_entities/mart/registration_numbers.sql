{# 法人が各国の登記・税などの登録で持つ番号。登録機関と確認に使った機関が同じ番号なら 1 行にする #}

select
    lei,
    registration_authority_code,
    registration_number,
    bool_or(is_registration_authority) as is_registration_authority,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'lei2') as source_sha256
from {{ ref('stg_registration_numbers') }}
group by lei, registration_authority_code, registration_number
order by registration_authority_code, registration_number, lei
