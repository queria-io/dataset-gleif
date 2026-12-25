"""GLEIF から LEI の全件とコードの一覧を取得し、取得したままの列で Parquet に書く。

- Golden Copy: LEI の登録内容（lei2）・LEI どうしの関係（rr）・親会社を届け出ない理由（repex）の全件の CSV
- GLEIF API: 登録機関・法的形態・LEI の発行機関の一覧
"""

import json
import logging
import shutil
import zipfile
from pathlib import Path

import duckdb

from shared.fetch import fetch, fetch_file, write_atomic

logger = logging.getLogger(__name__)

USER_AGENT = "queria-dataset-gleif"
LATEST = "https://goldencopy.gleif.org/api/v2/golden-copies/publishes/latest"
PAGE = "https://www.gleif.org/en/lei-data/gleif-golden-copy/download-the-golden-copy"
API = "https://api.gleif.org/api/v1"
FILES = ("lei2", "rr", "repex")
CODES = ("registration-authorities", "entity-legal-forms", "lei-issuers")


def fetch_json(url: str) -> dict:
    return json.loads(fetch(url, user_agent=USER_AGENT))


def copy_to_parquet(source: str, path: Path) -> int:
    with duckdb.connect() as conn:
        conn.execute(f"COPY (FROM {source}) TO '{path}' (COMPRESSION zstd)")
        return conn.execute(f"SELECT count(*) FROM '{path}'").fetchone()[0]


def fetch_golden_copy(name: str, publish: dict, data: Path) -> dict:
    """全件の CSV を取得して Parquet にする。行数が GLEIF の公表する件数と違えば止める。"""
    file = publish["full_file"]["csv"]
    archive, csv = data / f"{name}.zip", data / f"{name}.csv"
    record = fetch_file(file["url"], archive, user_agent=USER_AGENT, timeout=600)
    with zipfile.ZipFile(archive) as zipped:
        (member,) = zipped.namelist()
        with zipped.open(member) as source, csv.open("wb") as target:
            shutil.copyfileobj(source, target, 1 << 20)
    archive.unlink()
    rows = copy_to_parquet(
        f"read_csv('{csv}', all_varchar = true, header = true, delim = ',', quote = '\"', escape = '\"')",
        data / f"{name}.parquet",
    )
    csv.unlink()
    if rows != file["record_count"]:
        raise RuntimeError(f"{name}: {rows} rows, GLEIF says {file['record_count']}")
    logger.info("%s: %d rows", name, rows)
    return {"name": name, **record, "page_url": PAGE, "published_at": publish["publish_date"] + "+00:00"}


def fetch_codes(name: str, data: Path) -> None:
    """API の一覧を最後のページまで取得し、1 行が 1 件の Parquet にする。"""
    url, rows = f"{API}/{name}?page%5Bsize%5D=200", []
    while url:
        page = fetch_json(url)
        rows += [item["attributes"] for item in page["data"]]
        url = page["links"].get("next")
    if len(rows) != page["meta"]["pagination"]["total"]:
        raise RuntimeError(f"{name}: {len(rows)} rows, GLEIF says {page['meta']['pagination']['total']}")
    write_rows(rows, data / f"{name.replace('-', '_')}.parquet")
    logger.info("%s: %d rows", name, len(rows))


def write_rows(rows: list[dict], path: Path) -> None:
    source = path.with_suffix(".json")
    write_atomic(source, json.dumps(rows, ensure_ascii=False).encode())
    copy_to_parquet(f"read_json('{source}', format = 'array', sample_size = -1, convert_strings_to_integers = false)", path)


def fetch_all(data: Path) -> None:
    data.mkdir(exist_ok=True)
    latest = fetch_json(LATEST)["data"]
    write_rows([fetch_golden_copy(name, latest[name], data) for name in FILES], data / "source_file.parquet")
    for name in CODES:
        fetch_codes(name, data)
