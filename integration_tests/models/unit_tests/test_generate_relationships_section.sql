{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}

{%- set expected_claims_relationships -%}
to_patient AS
  semantic_model (patient_id) REFERENCES patient,
to_provider_location AS
  semantic_model (provider_id || '_' || provider_location_id) REFERENCES prover_location
{%- endset -%}

{%- set expected_dim_patient_relationships -%} {%- endset -%}

{%- set expected_dim_provider_location_relationships -%} {%- endset -%}

select
    'claims' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_relationships_section(claims_config.entities))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_claims_relationships)) }} as expected
union all
select
    'dim_patient' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_relationships_section(dim_patient_config.entities))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_patient_relationships)) }}
    as expected
union all
select
    'dim_provider_location' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_relationships_section(dim_provider_location_config.entities))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_provider_location_relationships)) }}
    as expected
