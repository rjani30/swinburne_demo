{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=["{{ update_scd2_indicators('vle_bk') }}"]
  )
}}

SELECT
    {{ generate_sk(['id_site', 'OMD_LOAD_DATETIME']) }} AS vle_sk,
    {{ generate_bk(['id_site']) }} AS vle_bk,
    id_site,
    code_module, -- [cite: 25]
    code_presentation, -- [cite: 26]
    activity_type, -- [cite: 27]
    week_from, -- [cite: 28]
    week_to, -- [cite: 29]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_vle') }}
{% if is_incremental() %}
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}