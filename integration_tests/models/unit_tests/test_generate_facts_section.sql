{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}

{%- set expected_claims_facts -%}
claims.total_claim_amount AS claim_amount
  COMMENT = 'Total billed amount across all claims',
claims.total_paid_amount AS paid_amount
  COMMENT = 'Total amount paid across all claims',
claims.total_adjustment_amount AS adjustment_amount
  COMMENT = 'Total contractual adjustments',
claims.avg_claim_amount AS claim_amount
  COMMENT = 'Average claim amount',
claims.avg_paid_amount AS paid_amount
  COMMENT = 'Average paid amount per claim',
claims.max_claim_amount AS claim_amount
  COMMENT = 'Maximum single claim amount',
claims.min_claim_amount AS claim_amount
  COMMENT = 'Minimum claim amount',
claims.paid_claim_count AS CASE WHEN claim_status = 'paid' THEN 1 ELSE 0 END
  COMMENT = 'Count of claims that have been paid',
claims.high_value_claim_revenue AS CASE WHEN claim_amount >= 5000 THEN claim_amount ELSE 0 END
  COMMENT = 'Total revenue from high value claims (>$5000)',
claims.net_revenue AS claim_amount - adjustment_amount
  COMMENT = 'Net revenue after adjustments (claim_amount - adjustment_amount)',
claims.write_off_amount AS claim_amount - paid_amount - adjustment_amount
  COMMENT = 'Amount written off (not paid or adjusted)'
{%- endset -%}

{%- set expected_dim_patient_facts -%}
dim_patient.active_patient_count AS CASE WHEN is_active = true THEN 1 ELSE 0 END
  COMMENT = 'Count of active patients',
dim_patient.inactive_patient_count AS CASE WHEN is_active = false THEN 1 ELSE 0 END
  COMMENT = 'Count of inactive patients'
{%- endset -%}

{%- set expected_dim_provider_location_facts -%}
dim_provider_location.active_location_count AS CASE WHEN is_active = true THEN 1 ELSE 0 END
  COMMENT = 'Count of active locations',
dim_provider_location.total_bed_capacity AS bed_count
  COMMENT = 'Total inpatient bed capacity across locations',
dim_provider_location.avg_bed_capacity AS bed_count
  COMMENT = 'Average bed capacity per location',
dim_provider_location.hospital_count AS CASE WHEN facility_type = 'hospital' THEN 1 ELSE 0 END
  COMMENT = 'Count of hospital facilities',
dim_provider_location.clinic_count AS CASE WHEN facility_type = 'clinic' THEN 1 ELSE 0 END
  COMMENT = 'Count of clinic facilities'
{%- endset -%}

select
    'claims' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_facts_section("claims", claims_config.measures))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_claims_facts)) }} as expected
union all
select
    'dim_patient' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_facts_section("dim_patient", dim_patient_config.measures))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_patient_facts)) }} as expected
union all
select
    'dim_provider_location' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_facts_section("dim_provider_location", dim_provider_location_config.measures))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_provider_location_facts)) }}
    as expected
