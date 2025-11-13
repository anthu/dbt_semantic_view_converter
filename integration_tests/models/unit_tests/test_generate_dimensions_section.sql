{%- set claims_config = dbt_semantic_view_converter.get_semantic_model_config("claims") -%}
{%- set dim_patient_config = dbt_semantic_view_converter.get_semantic_model_config("dim_patient") -%}
{%- set dim_provider_location_config = dbt_semantic_view_converter.get_semantic_model_config("dim_provider_location") -%}

{%- set expected_claims_dimensions -%}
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
{%- endset -%}

{%- set expected_dim_patient_dimensions -%}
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
{%- endset -%}

{%- set expected_dim_provider_location_dimensions -%}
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
{%- endset -%}

select
    'claims' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_dimensions_section("claims", claims_config.dimensions))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_claims_dimensions)) }} as expected
union all
select
    'dim_patient' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_dimensions_section("dim_patient", dim_patient_config.dimensions))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_patient_dimensions)) }} as expected
union all
select
    'dim_provider_location' as test_case,
    {{ dbt.string_literal(dbt.escape_single_quotes(dbt_semantic_view_converter.generate_dimensions_section("dim_provider_location", dim_provider_location_config.dimensions))) }}
    as actual,
    {{ dbt.string_literal(dbt.escape_single_quotes(expected_dim_provider_location_dimensions)) }}
    as expected
