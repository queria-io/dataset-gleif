-- 計算した法人番号が、国税庁の法人番号公表サイトの番号と合う（トヨタ自動車・三菱UFJフィナンシャル・グループ）
with expected(lei, legal_entity_number) as (
    values
        ('5493006W3QUS5LMH6R84', '1180301018771'),
        ('353800V2V8PUY9TK3E06', '4010001073486')
)

select expected.*, entities.legal_entity_number as calculated
from expected
left join {{ ref('entities') }} as entities using (lei)
where entities.legal_entity_number is distinct from expected.legal_entity_number
