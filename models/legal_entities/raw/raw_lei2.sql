{# LEI の登録内容の全件（LEI-CDF 3.1 の CSV）。取得したままの形 #}

select * from read_parquet('data/lei2.parquet')
