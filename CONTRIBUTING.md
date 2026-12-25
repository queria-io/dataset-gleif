# ビルドと更新

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl clone → python main.py → fdl commit
```

公開せずに確かめるときは、手元の DuckDB ファイルに作ります。

```bash
uv run python -c "import main; main.fetch()"
uv run dbt build --profiles-dir ci
```

- `pipelines/gleif.py` が全件の CSV（zip で約 600MB、展開すると約 6GB）を取得し、`data/` に Parquet で書きます。GLEIF が公表する件数と行数が違うと止まります
- 毎回、全件を取得して表を作り直します。取得と変換は約 2 分、dbt は約 30 秒です
- 日本の法人番号の計算は `macros/legal_entity_number.sql` にあります
