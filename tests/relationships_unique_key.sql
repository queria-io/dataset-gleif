-- 1 行が 1 つの関係
select lei, relationship_type, related_lei
from {{ ref('relationships') }}
group by all
having count(*) > 1
