{# 取得したファイルの記録。name（lei2・rr・repex）で各テーブルの行と結び付ける #}

select * from {{ ref('raw_source_file') }}
