{{
    config(
      materialized='table',
      schema='PRES_DBT',
      unique_key="id_student || '-' || code_module || '-' || code_presentation"
    )
}}

SELECT
    registration_sk,
    registration_bk,
    student_sk,
    student_bk,
    id_student,
    code_module,
    code_presentation,
    gender, --
    region, --
    highest_education, --
    age_band, --
    date_registration, --
    date_unregistration, --
    final_result, --
    
    -- Include the composite hash for auditing back to history
    omd_hash_full_record,
    
    current_timestamp() AS OMD_LOAD_DATETIME
FROM {{ ref('int_student_course') }}
-- Recreate the table with only the current active records
WHERE dbt_valid_to IS NULL