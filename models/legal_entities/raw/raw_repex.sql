{# 親会社を届け出ない理由の全件（Reporting Exceptions の CSV）。取得したままの形 #}

select * from read_parquet('data/repex.parquet')
