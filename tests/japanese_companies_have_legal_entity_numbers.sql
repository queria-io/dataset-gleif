-- 法務局の番号を持つ日本の法人の 95% 以上に法人番号が付く。番号の書き方が変わると足りなくなる
select count(*) as companies, count(legal_entity_number) as numbered
from {{ ref('entities') }}
where registration_authority_code = 'RA000412' and jurisdiction_code = 'JP' and entity_category <> 'SOLE_PROPRIETOR'
having count(legal_entity_number) < 0.95 * count(*) or count(*) = 0
