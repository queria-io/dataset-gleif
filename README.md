# LEI（取引主体識別子）

世界の法人やファンドに付く 20 桁の ID、LEI（Legal Entity Identifier）の全件を収録した Queria のデータセット（`queria/gleif`）です。GLEIF が公開している全件ファイル（Golden Copy）から、毎週作り直します。

| テーブル | 内容 |
| --- | --- |
| `legal_entities.entities` | LEI の登録内容。名称・所在地・法的形態・登記の番号・日本の法人番号・状態 |
| `legal_entities.registration_numbers` | 各国の登記・税などの番号。番号から LEI を引くときに使う |
| `legal_entities.other_names` | 旧名・屋号・別の言語の名前・ローマ字の名前 |
| `legal_entities.other_addresses` | 別の言語やローマ字で書いた住所 |
| `legal_entities.relationships` | 親会社・ファンドの運用会社・支店の本店など、LEI どうしの関係 |
| `legal_entities.reporting_exceptions` | 親会社を届け出ていない理由 |
| `legal_entities.successors` | 合併などで引き継いだ法人 |
| `legal_entities.events` | 商号変更・合併・解散などの出来事 |
| `legal_entities.registration_authorities` | 登録機関のコード |
| `legal_entities.legal_forms` | 法的形態のコード（ISO 20275） |
| `legal_entities.lei_issuers` | LEI の発行機関 |
| `legal_entities.source_files` | 取得したファイル |

```sql
-- 日本の会社の法人番号と LEI
SELECT legal_entity_number, lei, name
FROM gleif.legal_entities.entities
WHERE legal_entity_number IS NOT NULL AND entity_status = 'ACTIVE'
```

```sql
-- トヨタ自動車を最終の親会社とする法人
SELECT child.name, child.jurisdiction_code
FROM gleif.legal_entities.relationships AS r
JOIN gleif.legal_entities.entities AS child ON child.lei = r.lei
WHERE r.related_lei = '5493006W3QUS5LMH6R84'
  AND r.relationship_type = 'IS_ULTIMATELY_CONSOLIDATED_BY'
```

## 日本の法人番号

LEI の登録には、法人番号の代わりに会社法人等番号（12 桁）が書かれていることが多くあります。`legal_entity_number` は、これに検査用数字を付けて 13 桁にしたものです。LEI の登録の番号が誤っている場合や、番号を持たない有限責任事業組合などの場合は、国税庁の法人番号公表サイトに無い番号になります。

日本の LEI の多くは投資信託などのファンドで、法人番号はありません。

## 載せていないもの

- 個人事業主（`entity_category` が `SOLE_PROPRIETOR`）の名前・番号・番地・郵便番号。LEI と国・市区町村は載せています
- 名前・出来事の 6 件目より後。元の CSV が 1 つの法人につき 5 件までのためです

## 出典と利用条件

[GLEIF](https://www.gleif.org/)（Global Legal Entity Identifier Foundation）の [Golden Copy](https://www.gleif.org/en/lei-data/gleif-golden-copy/download-the-golden-copy) と [API](https://www.gleif.org/en/lei-data/gleif-api) のデータを加工して作成しています。GLEIF は LEI のデータを [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) で公開しています（[LEI Data Terms of Use](https://www.gleif.org/en/meta/lei-data-terms-of-use)）。GLEIF がこのデータセットを支援・承認しているものではありません。

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
