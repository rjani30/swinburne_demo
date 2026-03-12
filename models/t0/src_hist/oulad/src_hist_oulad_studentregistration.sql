{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=[
      "{{ update_scd2_indicators('registration_bk') }}"
    ]
  )
}}

WITH raw_data AS (
    SELECT * FROM {{ source('lnd_raw', 'lnd_raw_oulad_studentregistration') }}
    
    {% if is_incremental() %}
      -- High-water mark based on the timestamp column
      WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
    {% endif %}
)

SELECT
    -- Keys generated via Macros
    {{ generate_sk(['id_student', 'code_module', 'code_presentation', 'OMD_LOAD_DATETIME']) }} AS registration_sk,
    {{ generate_bk(['id_student', 'code_module', 'code_presentation']) }} AS registration_bk,
    
    -- The Full Record Hash: fingerprinting all business attributes for SCD Type 2 tracking
    {{ calculate_omd_hash([
        'id_student', 
        'code_module', 
        'code_presentation', 
        'date_registration', 
        'date_unregistration'
    ]) }} AS omd_hash_full_record,

    -- Attributes
    id_student,
    code_module,
    code_presentation,
    date_registration,
    date_unregistration,
    
    -- Metadata / Audit
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME

FROM raw_data