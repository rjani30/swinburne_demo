{{
  config(
    materialized='incremental',
    incremental_strategy='append',
    schema='src_hist',
    post_hook=["{{ update_scd2_indicators('course_bk') }}"]
  )
}}

SELECT
    {{ generate_sk(['code_module', 'code_presentation', 'OMD_LOAD_DATETIME']) }} AS course_sk,
    {{ generate_bk(['code_module', 'code_presentation']) }} AS course_bk,
    
    -- The Full Record Hash: used to detect changes in the course attributes
    {{ calculate_omd_hash([
        'code_module', 
        'code_presentation', 
        'length'
    ]) }} AS omd_hash_full_record,

    code_module,
    code_presentation,
    CAST(length AS INT) AS length, --
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_FILE_NAME,
    OMD_RECORD_SOURCE,
    'Y' AS OMD_CURRENT_RECORD_INDICATOR,
    CAST('9999-12-31' AS TIMESTAMP) AS OMD_EXPIRY_DATETIME
FROM {{ source('lnd_raw', 'lnd_raw_oulad_courses') }}

{% if is_incremental() %}
  -- Only process records with a load timestamp strictly greater than the current max
  WHERE OMD_LOAD_DATETIME > (SELECT MAX(OMD_LOAD_DATETIME) FROM {{ this }})
{% endif %}