{%- set line_break %}
{% endset -%}
{%- set parameters = [
    {
        "id": "simple_expression_indented",
        "actual": dbt_semantic_view_converter.wrap_long_expression("column_name"),
        "expected": "    column_name"
    },
    {
        "id": "long_expression_indented",
        "actual": dbt_semantic_view_converter.wrap_long_expression("COALESCE(column_a, column_b, column_c)"),
        "expected": "    COALESCE(column_a, column_b, column_c)"
    },
    {
        "id": "case",
        "actual": dbt_semantic_view_converter.wrap_long_expression("CASE WHEN status = active THEN 1 WHEN status = inactive THEN 0 ELSE NULL END"),
        "expected": "    CASE" ~ line_break ~ "      WHEN status = active THEN 1" ~ line_break ~ "      WHEN status = inactive THEN 0" ~ line_break ~ "      ELSE NULL" ~ line_break ~ "      END"
    },
    {
        "id": "lowercase_case_formatted",
        "actual": dbt_semantic_view_converter.wrap_long_expression("case when x = 1 then a else c end"),
        "expected": "    case" ~ line_break ~ "      WHEN x = 1 THEN a" ~ line_break ~ "      ELSE c" ~ line_break ~ "      END"
    },
    {
        "id": "mixed_case_formatted",
        "actual": dbt_semantic_view_converter.wrap_long_expression("Case When priority = high Then 1 Else 0 End"),
        "expected": "    Case" ~ line_break ~ "      WHEN priority = high THEN 1" ~ line_break ~ "      ELSE 0" ~ line_break ~ "      END"
    }
] -%}

{%- for parameter in parameters %}
    select
        {{ dbt.string_literal(parameter.id) }} as id,
        {{ dbt.string_literal(parameter.actual) }} as actual,
        {{ dbt.string_literal(parameter.expected) }} as expected
    {% if not loop.last -%}
        union all
    {%- endif -%}
{%- endfor -%}
