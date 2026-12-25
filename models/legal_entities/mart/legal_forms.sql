{# 法的形態のコード（ISO 20275）の一覧 #}

select * from {{ ref('stg_legal_forms') }}
order by legal_form_code, name_language_code, name
