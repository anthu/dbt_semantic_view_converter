{%- set parameters = [
    {
        "id": "sum_with_count_suffix",
        "actual": dbt_semantic_view_converter.generate_metric_name("order_count", "sum"),
        "expected": "total_count"
    },
    {
        "id": "sum_with_count_name",
        "actual": dbt_semantic_view_converter.generate_metric_name("count", "sum"),
        "expected": "total_count"
    },
    {
        "id": "sum_with_total_suffix",
        "actual": dbt_semantic_view_converter.generate_metric_name("revenue_total", "sum"),
        "expected": "revenue_total"
    },
    {
        "id": "sum_with_amount_suffix",
        "actual": dbt_semantic_view_converter.generate_metric_name("price_amount", "sum"),
        "expected": "price_amount"
    },
    {
        "id": "sum_with_value_suffix",
        "actual": dbt_semantic_view_converter.generate_metric_name("item_value", "sum"),
        "expected": "item_value"
    },
    {
        "id": "sum_regular_name",
        "actual": dbt_semantic_view_converter.generate_metric_name("revenue", "sum"),
        "expected": "total_revenue"
    },
    {
        "id": "avg_aggregation",
        "actual": dbt_semantic_view_converter.generate_metric_name("price", "avg"),
        "expected": "avg_price"
    },
    {
        "id": "average_aggregation",
        "actual": dbt_semantic_view_converter.generate_metric_name("rating", "average"),
        "expected": "avg_rating"
    },
    {
        "id": "count_without_suffix",
        "actual": dbt_semantic_view_converter.generate_metric_name("orders", "count"),
        "expected": "orders_count"
    },
    {
        "id": "count_with_suffix",
        "actual": dbt_semantic_view_converter.generate_metric_name("order_count", "count"),
        "expected": "order_count"
    },
    {
        "id": "count_distinct_without_prefix",
        "actual": dbt_semantic_view_converter.generate_metric_name("customer_id", "count_distinct"),
        "expected": "unique_customer_id"
    },
    {
        "id": "count_distinct_with_prefix",
        "actual": dbt_semantic_view_converter.generate_metric_name("unique_users", "count_distinct"),
        "expected": "unique_users"
    },
    {
        "id": "min_aggregation",
        "actual": dbt_semantic_view_converter.generate_metric_name("price", "min"),
        "expected": "min_price"
    },
    {
        "id": "max_aggregation",
        "actual": dbt_semantic_view_converter.generate_metric_name("temperature", "max"),
        "expected": "max_temperature"
    },
    {
        "id": "median_aggregation",
        "actual": dbt_semantic_view_converter.generate_metric_name("response_time", "median"),
        "expected": "median_response_time"
    }
] -%}

{%- for parameter in parameters %}
    select
        {{ dbt.string_literal(parameter.id) }} as test_case,
        {{ dbt.string_literal(parameter.actual) }} as actual,
        {{ dbt.string_literal(parameter.expected) }} as expected
    {% if not loop.last -%}
        union all
    {%- endif -%}
{%- endfor -%}
