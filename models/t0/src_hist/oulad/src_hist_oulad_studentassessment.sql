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
    id_student,
    id_assessment, -- [cite: 56]
    date_submitted, -- [cite: 57]
    is_banked, -- [cite: 58]
    score, -- [cite: 59]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_studentassessment') }}
{% if is_incremental() %}
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}