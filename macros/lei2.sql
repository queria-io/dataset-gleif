{# LEI の全件の CSV は、繰り返しの項目を「名前.番号.項目」の列に最大 5 件まで横に並べている。縦に並べ直すためのマクロ #}

{# 1 件を STRUCT にして 1〜5 件目を並べ、行に展開する。fields は {新しい列名: CSV の項目名} #}
{% macro unnest_repeated(prefix, fields) -%}
unnest([
    {%- for i in range(1, 6) %}
    { {%- for name, field in fields.items() %}'{{ name }}': "{{ prefix }}.{{ i }}{{ field }}"{{ ", " if not loop.last }}{% endfor -%} }{{ "," if not loop.last }}
    {%- endfor %}
])
{%- endmacro %}

{# 住所の項目。prefix は CSV の列名の前半、is_hidden は個人事業主の行 #}
{% macro address_columns(prefix, name, is_hidden) -%}
    case when not {{ is_hidden }} then concat_ws(', ', "{{ prefix }}.FirstAddressLine", "{{ prefix }}.AdditionalAddressLine.1", "{{ prefix }}.AdditionalAddressLine.2", "{{ prefix }}.AdditionalAddressLine.3") end as {{ name }}_address,
    case when not {{ is_hidden }} then "{{ prefix }}.AddressNumber" end as {{ name }}_address_street_number,
    case when not {{ is_hidden }} then "{{ prefix }}.AddressNumberWithinBuilding" end as {{ name }}_address_building_number,
    case when not {{ is_hidden }} then "{{ prefix }}.MailRouting" end as {{ name }}_address_mail_routing,
    "{{ prefix }}.City" as {{ name }}_address_city,
    "{{ prefix }}.Region" as {{ name }}_address_region_code,
    "{{ prefix }}.Country" as {{ name }}_address_country_code,
    case when not {{ is_hidden }} then "{{ prefix }}.PostalCode" end as {{ name }}_address_postal_code
{%- endmacro %}

{# 日時の文字列に書かれた、その土地の日付 #}
{% macro local_date(column) -%}
cast(left("{{ column }}", 10) as date)
{%- endmacro %}

{# 番号が無いことを表す語を NULL にする #}
{% macro registered_number(column) -%}
case when lower({{ column }}) not in ('n/a', 'n.a.', 'n.v.', 'na', 'none') then {{ column }} end
{%- endmacro %}

{# 番号の付いた期間から、種類が type のものの開始日か終了日を取り出す。2 つあるときは終わりの新しいもの #}
{% macro period(type, edge) -%}
    (list_reverse_sort(list_filter([
        {%- for i in range(1, 6) %}
        {'end': "Relationship.Period.{{ i }}.endDate", 'start': "Relationship.Period.{{ i }}.startDate", 'type': "Relationship.Period.{{ i }}.periodType"}{{ "," if not loop.last }}
        {%- endfor %}
    ], lambda p: p.type = '{{ type }}'))[1])['{{ edge }}']
{%- endmacro %}
