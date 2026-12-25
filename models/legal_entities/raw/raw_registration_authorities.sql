{# 登録機関の一覧（GLEIF API）。取得したままの形 #}

select * from read_parquet('data/registration_authorities.parquet')
