{# LEI の発行機関の一覧 #}

select * from {{ ref('stg_lei_issuers') }}
order by lei
