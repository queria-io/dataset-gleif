{# 正式名のほかの名前を縦に並べる。個人事業主は除く #}

with names as (
    select
        LEI as lei,
        {{ unnest_repeated("Entity.OtherEntityNames.OtherEntityName", {"name": "", "language_code": ".xmllang", "name_type": ".type"}) }} as n
    from {{ ref('raw_lei2') }}
    where "Entity.EntityCategory" <> 'SOLE_PROPRIETOR' and "Entity.OtherEntityNames.OtherEntityName.1" is not null
    union all
    select
        LEI as lei,
        {{ unnest_repeated("Entity.TransliteratedOtherEntityNames.TransliteratedOtherEntityName", {"name": "", "language_code": ".xmllang", "name_type": ".type"}) }} as n
    from {{ ref('raw_lei2') }}
    where "Entity.EntityCategory" <> 'SOLE_PROPRIETOR' and "Entity.TransliteratedOtherEntityNames.TransliteratedOtherEntityName.1" is not null
)

select
    lei,
    n.name,
    n.name_type,
    n.language_code as name_language_code
from names
where n.name is not null
