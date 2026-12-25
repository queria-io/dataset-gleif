{# LEI どうしの関係の全件（RR-CDF 2.1 の CSV）。取得したままの形 #}

select * from read_parquet('data/rr.parquet')
