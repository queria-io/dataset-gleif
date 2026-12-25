{# LEI の登録内容。日本の法人には、登記の番号から作った法人番号を付ける #}

with legal_entity_numbers as (
    select
        lei,
        -- 国税庁と法務局の番号を、仮のコードや金融庁の登録の番号より優先する
        arg_min(legal_entity_number, list_position(['RA001075', 'RA000412'], registration_authority_code) is null) as legal_entity_number
    from {{ ref('stg_registration_numbers') }}
    where legal_entity_number is not null
    group by lei
)

select
    entities.*,
    legal_entity_numbers.legal_entity_number,
    'https://search.gleif.org/#/record/' || entities.lei as source_url,
    (select sha256 from {{ ref('stg_source_file') }} where name = 'lei2') as source_sha256
from {{ ref('stg_entities') }} as entities
left join legal_entity_numbers using (lei)
order by entities.lei
