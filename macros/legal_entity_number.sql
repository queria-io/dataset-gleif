{# 日本の登記の番号から 13 桁の法人番号を作る。

   会社法人等番号（12 桁）は、先頭に検査用数字を付けると法人番号になる。検査用数字は
   9 - ((右から n 桁目の数字 × Q_n) の合計 を 9 で割った余り)、Q_n は n が奇数なら 1、偶数なら 2
   （法人番号の指定等に関する省令）。

   読むのは、登録機関が法務局（RA000412）・国税庁（RA001075）の番号と、日本の法人に付いた仮のコード（RA888888）・
   金融庁（RA000413）の番号。13 桁の番号は、検査用数字が合うときだけ法人番号とみなす。金融庁の 12 桁の番号は、
   法人番号を持たない投資事業有限責任組合などの登記の番号なので読まない。 #}
{% macro legal_entity_number(authority, number, jurisdiction) -%}
{%- set digits = "regexp_replace(translate(" ~ number ~ ", '０１２３４５６７８９', '0123456789'), '[^0-9]', '', 'g')" -%}
case
    when {{ authority }} in ('RA000413', 'RA888888') and {{ jurisdiction }} is distinct from 'JP' then null
    when length({{ digits }}) = 12 and {{ authority }} in ('RA000412', 'RA001075', 'RA888888')
        then {{ check_digit(digits) }} || {{ digits }}
    when length({{ digits }}) = 13 and {{ authority }} in ('RA000412', 'RA000413', 'RA001075', 'RA888888')
        and left({{ digits }}, 1) = {{ check_digit("right(" ~ digits ~ ", 12)") }}
        then {{ digits }}
end
{%- endmacro %}

{% macro check_digit(base_number) -%}
cast(9 - (
    {%- for n in range(1, 13) %}
    cast(substr({{ base_number }}, {{ 13 - n }}, 1) as integer) * {{ 1 if n % 2 == 1 else 2 }}{{ " +" if not loop.last }}
    {%- endfor %}
) % 9 as varchar)
{%- endmacro %}
