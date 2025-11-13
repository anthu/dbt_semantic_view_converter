{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}
{%- set nonexistent_config = dbt_semantic_view_converter.get_semantic_model_config("nonexistent_semantic_model") -%}

{%- set parameters = [
    {
        "id": "claims_model_exists",
        "actual": "not_null" if claims_config else "null",
        "expected": "not_null"
    },
    {
        "id": "claims_model_has_name",
        "actual": "has_name" if claims_config and claims_config.name else "no_name",
        "expected": "has_name"
    },
    {
        "id": "claims_model_has_description",
        "actual": "has_description" if claims_config and claims_config.description else "no_description",
        "expected": "has_description"
    },
    {
        "id": "claims_model_has_entities",
        "actual": "has_entities" if claims_config and claims_config.entities and claims_config.entities | length > 0 else "no_entities",
        "expected": "has_entities"
    },
    {
        "id": "claims_model_has_dimensions",
        "actual": "has_dimensions" if claims_config and claims_config.dimensions and claims_config.dimensions | length > 0 else "no_dimensions",
        "expected": "has_dimensions"
    },
    {
        "id": "claims_model_has_measures",
        "actual": "has_measures" if claims_config and claims_config.measures and claims_config.measures | length > 0 else "no_measures",
        "expected": "has_measures"
    },
    {
        "id": "dim_patient_model_exists",
        "actual": "not_null" if dim_patient_config else "null",
        "expected": "not_null"
    },
    {
        "id": "dim_patient_model_has_name",
        "actual": "has_name" if dim_patient_config and dim_patient_config.name else "no_name",
        "expected": "has_name"
    },
    {
        "id": "dim_provider_location_model_exists",
        "actual": "not_null" if dim_provider_location_config else "null",
        "expected": "not_null"
    },
    {
        "id": "dim_provider_location_model_has_name",
        "actual": "has_name" if dim_provider_location_config and dim_provider_location_config.name else "no_name",
        "expected": "has_name"
    },
    {
        "id": "nonexistent_model_returns_null",
        "actual": "null" if not nonexistent_config else "not_null",
        "expected": "null"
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
