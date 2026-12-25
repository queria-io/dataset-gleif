{# LEI の発行機関の一覧（GLEIF API）。取得したままの形 #}

select * from read_parquet('data/lei_issuers.parquet')
