{# 登録機関のコードの一覧 #}

select * from {{ ref('stg_registration_authorities') }}
order by registration_authority_code
