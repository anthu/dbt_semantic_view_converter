{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}

{%- set expected_claims_metrics -%}
claims.claim_count AS COUNT(claim_id)
  COMMENT = 'Total number of claims',
claims.total_claim_amount AS SUM(claim_amount)
  COMMENT = 'Total billed amount across all claims',
claims.total_paid_amount AS SUM(paid_amount)
  COMMENT = 'Total amount paid across all claims',
claims.total_adjustment_amount AS SUM(adjustment_amount)
  COMMENT = 'Total contractual adjustments',
claims.avg_avg_claim_amount AS AVG(claim_amount)
  COMMENT = 'Average claim amount',
claims.avg_avg_paid_amount AS AVG(paid_amount)
  COMMENT = 'Average paid amount per claim',
claims.max_max_claim_amount AS MAX(claim_amount)
  COMMENT = 'Maximum single claim amount',
claims.min_min_claim_amount AS MIN(claim_amount)
  COMMENT = 'Minimum claim amount',
claims.unique_patients AS COUNT(DISTINCT patient_id)
  COMMENT = 'Count of unique patients with claims',
claims.unique_diagnosis_codes AS COUNT(DISTINCT diagnosis_code)
  COMMENT = 'Count of unique diagnosis codes',
claims.total_count AS SUM(CASE WHEN claim_status = 'paid' THEN 1 ELSE 0 END)
  COMMENT = 'Count of claims that have been paid',
claims.total_high_value_claim_revenue AS SUM(CASE WHEN claim_amount >= 5000 THEN claim_amount ELSE 0 END)
  COMMENT = 'Total revenue from high value claims (>$5000)',
claims.total_net_revenue AS SUM(claim_amount - adjustment_amount)
  COMMENT = 'Net revenue after adjustments (claim_amount - adjustment_amount)',
claims.write_off_amount AS SUM(claim_amount - paid_amount - adjustment_amount)
  COMMENT = 'Amount written off (not paid or adjusted)'
{%- endset -%}

{%- set expected_dim_patient_metrics -%}
dim_patient.patient_count AS COUNT(patient_id)
  COMMENT = 'Total number of patients',
dim_patient.total_count AS SUM(CASE WHEN is_active = true THEN 1 ELSE 0 END)
  COMMENT = 'Count of active patients',
dim_patient.total_count AS SUM(CASE WHEN is_active = false THEN 1 ELSE 0 END)
  COMMENT = 'Count of inactive patients'
{%- endset -%}

{%- set expected_dim_provider_location_metrics -%}
dim_provider_location.location_count AS COUNT(provider_location_id)
  COMMENT = 'Total number of provider locations',
dim_provider_location.unique_providers AS COUNT(DISTINCT provider_id)
  COMMENT = 'Count of unique provider organizations',
dim_provider_location.total_count AS SUM(CASE WHEN is_active = true THEN 1 ELSE 0 END)
  COMMENT = 'Count of active locations',
dim_provider_location.total_total_bed_capacity AS SUM(bed_count)
  COMMENT = 'Total inpatient bed capacity across locations',
dim_provider_location.avg_avg_bed_capacity AS AVG(bed_count)
  COMMENT = 'Average bed capacity per location',
dim_provider_location.total_count AS SUM(CASE WHEN facility_type = 'hospital' THEN 1 ELSE 0 END)
  COMMENT = 'Count of hospital facilities',
dim_provider_location.total_count AS SUM(CASE WHEN facility_type = 'clinic' THEN 1 ELSE 0 END)
  COMMENT = 'Count of clinic facilities'
{%- endset -%}

select
    'claims' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_metrics_section("claims", claims_config.measures))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_claims_metrics)) }} as expected
union all
select
    'dim_patient' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_metrics_section("dim_patient", dim_patient_config.measures))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_patient_metrics)) }} as expected
union all
select
    'dim_provider_location' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_metrics_section("dim_provider_location", dim_provider_location_config.measures))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_provider_location_metrics)) }}
    as expected
