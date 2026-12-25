{# 承継先を縦に並べる #}

with successors as (
    select
        LEI as lei,
        {{ unnest_repeated("Entity.SuccessorEntity", {"lei": ".SuccessorLEI", "name": ".SuccessorEntityName"}) }} as s
    from {{ ref('raw_lei2') }}
    where coalesce("Entity.SuccessorEntity.1.SuccessorLEI", "Entity.SuccessorEntity.1.SuccessorEntityName") is not null
)

select
    lei,
    s.lei as successor_lei,
    s.name as successor_name
from successors
where coalesce(s.lei, s.name) is not null
