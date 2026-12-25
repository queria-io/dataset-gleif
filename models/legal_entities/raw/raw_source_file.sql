{# 取得したファイルの記録。pipelines/gleif.py が書く #}

select * from read_parquet('data/source_file.parquet')
