{# 法的形態の一覧（GLEIF API、ISO 20275）。取得したままの形 #}

select * from read_parquet('data/entity_legal_forms.parquet')
