{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=["{{ update_scd2_indicators('student_assessment_bk') }}"]
  )
}}

SELECT
    {{ generate_sk(['id_student', 'id_assessment', 'OMD_LOAD_DATETIME']) }} AS student_assessment_sk,
    {{ generate_bk(['id_student', 'id_assessment']) }} AS student_assessment_bk,
    
    -- The Full Record Hash: captures all business values to detect data drift
    {{ calculate_omd_hash([
        'id_student', 
        'id_assessment', 
        'date_submitted', 
        'is_banked', 
        'score'
    ]) }} AS omd_hash_full_record,

    id_student, --
    id_assessment, --
    date_submitted, --
    is_banked, --
    score, --
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_studentassessment') }}

{% if is_incremental() %}
  -- Only process records that arrived after the last known load
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}