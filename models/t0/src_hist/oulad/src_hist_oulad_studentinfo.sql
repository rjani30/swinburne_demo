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
    id_student,
    code_module, -- [cite: 32]
    code_presentation, -- [cite: 33]
    gender, -- [cite: 36]
    region, -- [cite: 37]
    highest_education, -- [cite: 38]
    imd_band, -- [cite: 39]
    age_band, -- [cite: 40]
    num_of_prev_attempts, -- [cite: 41]
    studied_credits, -- [cite: 42]
    disability, -- [cite: 43]
    final_result, -- [cite: 43]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_studentinfo') }}
{% if is_incremental() %}
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}