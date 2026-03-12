{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=["{{ update_scd2_indicators('student_vle_bk') }}"]
  )
}}

SELECT
    {{ generate_sk(['id_student', 'id_site', 'code_module','code_presentation','date', 'OMD_LOAD_DATETIME']) }} AS student_vle_sk,
    {{ generate_bk(['id_student', 'id_site', 'code_module','code_presentation','date']) }} AS student_vle_bk,
    id_student,
    code_module, -- [cite: 64]
    code_presentation, -- [cite: 65]
    id_site, -- [cite: 68]
    date, -- [cite: 69]
    sum_click, -- [cite: 71]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_studentvle') }}
{% if is_incremental() %}
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}