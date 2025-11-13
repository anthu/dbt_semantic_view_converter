{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}

{%- set expected_claims_semantic_view -%}
CREATE OR REPLACE SEMANTIC VIEW test_claims_view
  TABLES (
    claims AS fct_claims
      PRIMARY KEY (claim_id)
  )
  RELATIONSHIPS (
    to_patient AS
      semantic_model (patient_id) REFERENCES patient,
    to_provider_location AS
      semantic_model (provider_id || '_' || provider_location_id) REFERENCES prover_location
  )
  FACTS (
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
  )
  DIMENSIONS (
    claims.claim_date AS DATE_TRUNC('DAY', claim_date),
    claims.service_date AS DATE_TRUNC('DAY', service_date),
    claims.claim_number AS claim_number,
    claims.claim_status AS claim_status,
    claims.diagnosis_code AS diagnosis_code,
    claims.procedure_code AS procedure_code,
    claims.provider_id AS provider_id,
    claims.provider_location_id AS provider_location_id,
    claims.claim_status_category AS (
        CASE
      WHEN claim_status IN ('paid', 'approved') THEN 'completed'
      WHEN claim_status = 'submitted' THEN 'pending'
      WHEN claim_status = 'denied' THEN 'denied'
      ELSE 'other'
    END
    )
      COMMENT = 'Grouped claim status (paid, pending, denied)',
    claims.high_value_claim AS (
        CASE
      WHEN claim_amount >= 5000 THEN 'high_value'
      ELSE 'standard'
    END
    )
      COMMENT = 'Flag for high value claims (>$5000)',
    claims.diagnosis_category AS (
        CASE
      WHEN diagnosis_code LIKE 'E%' THEN 'endocrine_metabolic'
      WHEN diagnosis_code LIKE 'I%' THEN 'circulatory'
      WHEN diagnosis_code LIKE 'J%' THEN 'respiratory'
      WHEN diagnosis_code LIKE 'M%' THEN 'musculoskeletal'
      WHEN diagnosis_code LIKE 'Z%' THEN 'preventive_screening'
      ELSE 'other'
    END
    )
      COMMENT = 'Disease category based on ICD-10 code'
  )
  METRICS (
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
  )
  COPY GRANTS
  COMMENT = 'Healthcare claims semantic model with comprehensive metrics'
{%- endset -%}

{%- set expected_dim_patient_semantic_view -%}
CREATE OR REPLACE SEMANTIC VIEW test_dim_patient_view
  TABLES (
    dim_patient AS dim_patient
      PRIMARY KEY (patient_id)
  )
  FACTS (
    dim_patient.active_patient_count AS CASE WHEN is_active = true THEN 1 ELSE 0 END
      COMMENT = 'Count of active patients',
    dim_patient.inactive_patient_count AS CASE WHEN is_active = false THEN 1 ELSE 0 END
      COMMENT = 'Count of inactive patients'
  )
  DIMENSIONS (
    dim_patient.patient_mrn AS patient_mrn
      COMMENT = 'Medical record number',
    dim_patient.first_name AS first_name,
    dim_patient.last_name AS last_name,
    dim_patient.gender AS gender
      COMMENT = 'Patient gender (M/F)',
    dim_patient.insurance_type AS insurance_type
      COMMENT = 'Type of insurance coverage',
    dim_patient.city AS city
      COMMENT = 'Patient city of residence',
    dim_patient.state AS state
      COMMENT = 'Patient state of residence',
    dim_patient.is_active AS is_active
      COMMENT = 'Whether patient is currently active',
    dim_patient.date_of_birth AS DATE_TRUNC('DAY', date_of_birth),
    dim_patient.enrollment_date AS DATE_TRUNC('DAY', enrollment_date),
    dim_patient.age_group AS (
        CASE
      WHEN EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM date_of_birth) < 18 THEN 'pediatric'
      WHEN EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM date_of_birth) < 65 THEN 'adult'
      ELSE 'senior'
    END
    )
      COMMENT = 'Patient age group',
    dim_patient.insurance_category AS (
        CASE
      WHEN insurance_type IN ('commercial', 'private') THEN 'private_insurance'
      WHEN insurance_type = 'medicare' THEN 'government_medicare'
      WHEN insurance_type = 'medicaid' THEN 'government_medicaid'
      ELSE 'other'
    END
    )
      COMMENT = 'Grouped insurance categories',
    dim_patient.measure_time AS current_date
  )
  METRICS (
    dim_patient.patient_count AS COUNT(patient_id)
      COMMENT = 'Total number of patients',
    dim_patient.total_count AS SUM(CASE WHEN is_active = true THEN 1 ELSE 0 END)
      COMMENT = 'Count of active patients',
    dim_patient.total_count AS SUM(CASE WHEN is_active = false THEN 1 ELSE 0 END)
      COMMENT = 'Count of inactive patients'
  )
  COPY GRANTS
  COMMENT = 'Patient dimension semantic model with demographic and enrollment metrics'
{%- endset -%}

{%- set expected_dim_provider_location_semantic_view -%}
CREATE OR REPLACE SEMANTIC VIEW test_provider_location_view
  TABLES (
    dim_provider_location AS dim_provider_location
      PRIMARY KEY (provider_id || '_' || provider_location_id)
  )
  FACTS (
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
  )
  DIMENSIONS (
    dim_provider_location.provider_id AS provider_id
      COMMENT = 'Provider organization identifier',
    dim_provider_location.provider_location_id AS provider_location_id
      COMMENT = 'Location identifier within provider',
    dim_provider_location.provider_name AS provider_name
      COMMENT = 'Name of the provider organization',
    dim_provider_location.provider_npi AS provider_npi
      COMMENT = 'National Provider Identifier',
    dim_provider_location.location_name AS location_name
      COMMENT = 'Name of the specific location',
    dim_provider_location.facility_type AS facility_type
      COMMENT = 'Type of facility (hospital, clinic, etc.)',
    dim_provider_location.specialty AS specialty
      COMMENT = 'Medical specialty of the provider location',
    dim_provider_location.city AS city
      COMMENT = 'City where facility is located',
    dim_provider_location.state AS state
      COMMENT = 'State where facility is located',
    dim_provider_location.zip_code AS zip_code
      COMMENT = 'Facility ZIP code',
    dim_provider_location.is_active AS is_active
      COMMENT = 'Whether location is currently active',
    dim_provider_location.opened_date AS DATE_TRUNC('DAY', opened_date),
    dim_provider_location.has_beds AS (
        CASE
      WHEN bed_count > 0 THEN 'has_beds'
      ELSE 'no_beds'
    END
    )
      COMMENT = 'Whether facility has inpatient beds',
    dim_provider_location.facility_size AS (
        CASE
      WHEN bed_count = 0 THEN 'outpatient_only'
      WHEN bed_count < 100 THEN 'small'
      WHEN bed_count < 250 THEN 'medium'
      ELSE 'large'
    END
    )
      COMMENT = 'Size category based on bed count',
    dim_provider_location.measure_time AS current_date
  )
  METRICS (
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
  )
  COPY GRANTS
  COMMENT = 'Provider location dimension semantic model with facility and provider metrics'
{%- endset -%}

select
    'claim' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_semantic_view_sql(claims_config, "test_claims_view"))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_claims_semantic_view)) }} as expected
union all
select
    'dim_patient' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_semantic_view_sql(dim_patient_config, "test_dim_patient_view"))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_patient_semantic_view)) }}
    as expected
union all
select
    'dim_provider_location' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_semantic_view_sql(dim_provider_location_config, "test_provider_location_view"))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_provider_location_semantic_view)) }}
    as expected
