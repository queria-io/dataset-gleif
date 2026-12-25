{# 親会社を届け出ない理由を縦に並べる #}

select distinct
    LEI as lei,
    "Exception.Category" as parent_type,
    unnest([{% for i in range(1, 6) %}"Exception.Reason.{{ i }}"{{ ", " if not loop.last }}{% endfor %}]) as reason
from {{ ref('raw_repex') }}
