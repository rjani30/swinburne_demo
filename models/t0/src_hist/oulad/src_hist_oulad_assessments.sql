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
    
    -- The Full Record Hash: used to detect changes for SCD Type 2
    {{ calculate_omd_hash([
        'id_assessment', 
        'code_module', 
        'code_presentation', 
        'assessment_type', 
        'date', 
        'weight'
    ]) }} AS omd_hash_full_record,

    id_assessment,
    code_module, --
    code_presentation, --
    assessment_type, --
    date, --
    weight, --
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_assessments') }}

{% if is_incremental() %}
  -- Only pull records newer than the last load
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}