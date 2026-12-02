{# Converts an amount exported as text with a decimal comma ("4,90") into a decimal. #}
{% macro parse_eur(column) -%}
    cast(replace(nullif(trim({{ column }}), ''), ',', '.') as decimal(12, 2))
{%- endmacro %}
