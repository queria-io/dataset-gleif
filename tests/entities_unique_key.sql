-- 1 行が 1 つの LEI
select lei
from {{ ref('entities') }}
group by lei
having count(*) > 1
