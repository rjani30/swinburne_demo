{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=["{{ update_scd2_indicators('student_bk') }}"]
  )
}}

SELECT
    {{ generate_sk(['id_student', 'code_module', 'code_presentation', 'OMD_LOAD_DATETIME']) }} AS student_sk,
    {{ generate_bk(['id_student', 'code_module', 'code_presentation']) }} AS student_bk,
    
    -- The Full Record Hash: used to detect any change in the student's status or profile
    {{ calculate_omd_hash([
        'id_student', 
        'code_module', 
        'code_presentation', 
        'gender', 
        'region', 
        'highest_education', 
        'imd_band', 
        'age_band', 
        'num_of_prev_attempts', 
        'studied_credits', 
        'disability', 
        'final_result'
    ]) }} AS omd_hash_full_record,

    id_student,
    code_module,
    code_presentation,
    gender,
    region,
    highest_education,
    imd_band,
    age_band,
    num_of_prev_attempts,
    studied_credits,
    disability,
    final_result,
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_studentinfo') }}

{% if is_incremental() %}

    -- Only process records that arrived after the last known load
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}