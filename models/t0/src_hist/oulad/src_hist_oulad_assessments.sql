{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=["{{ update_scd2_indicators('assessment_bk') }}"]
  )
}}

SELECT
    {{ generate_sk(['id_assessment', 'OMD_LOAD_DATETIME']) }} AS assessment_sk,
    {{ generate_bk(['id_assessment']) }} AS assessment_bk,
   id_assessment,
   code_module, -- [cite: 11]
    code_presentation, -- [cite: 12]
    assessment_type, -- [cite: 14]
    date, -- [cite: 15]
    weight, -- [cite: 17]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_assessments') }}
{% if is_incremental() %}
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}