{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}

{%- set expected_claims_tables -%}
claims AS fct_claims
  PRIMARY KEY (claim_id)
{%- endset -%}

{%- set expected_dim_patient_tables -%}
dim_patient AS dim_patient
  PRIMARY KEY (patient_id)
{%- endset -%}

{%- set expected_dim_provider_location_tables -%}
dim_provider_location AS dim_provider_location
  PRIMARY KEY (provider_id || '_' || provider_location_id)
{%- endset -%}

select
    'claims' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_tables_section(claims_config.name, "fct_claims", claims_config.entities))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_claims_tables)) }} as expected
union all
select
    'dim_patient' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_tables_section(dim_patient_config.name, "dim_patient", dim_patient_config.entities))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_patient_tables)) }} as expected
union all
select
    'dim_provider_location' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_tables_section(dim_provider_location_config.name, "dim_provider_location", dim_provider_location_config.entities))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_provider_location_tables)) }}
    as expected
