-- Test various ref() formats for extract_table_name_from_ref macro
select
    'basic_ref' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("ref(' orders ')") }}' as actual,
    ' orders ' as expected

union all

select
    'double_quote_ref' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("ref(\"customers\")") }}' as actual,
    'customers' as expected

union all

select
    'plain_string' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("' products '") }}' as actual,
    ' products ' as expected

union all

select
    'plain_no_quotes' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("items") }}' as actual,
    'items' as expected

union all

select
    'plain_double_quote_string' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("\"suppliers\"") }}' as actual,
    'suppliers' as expected

union all

select
    'empty_string' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("") }}' as actual,
    'unknown_table' as expected

union all

select
    'complex_table_name_with_underscores' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("ref(' dim_customer_orders ')") }}'
    as actual,
    ' dim_customer_orders ' as expected

union all

select
    'table_name_with_numbers' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("ref(\"orders_2024\")") }}'
    as actual,
    'orders_2024' as expected

union all

select
    'table_with_prefix' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("ref(' stg_orders ')") }}'
    as actual,
    ' stg_orders ' as expected

union all

select
    'table_with_multiple_underscores' as test_case,
    '{{ dbt_semantic_view_converter.extract_table_name_from_ref("ref(' dim_order_line_items ')") }}'
    as actual,
    ' dim_order_line_items ' as expected
