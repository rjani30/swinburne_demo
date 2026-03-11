
{% macro update_scd2_indicators(bk_column) %}
  {% if is_incremental() %}
    -- Expire previous records for the Business Keys that were just inserted
    UPDATE {{ this }} 
    SET 
        OMD_CURRENT_RECORD_INDICATOR = 'N',
        OMD_EXPIRY_DATETIME = CURRENT_TIMESTAMP()
    WHERE {{ bk_column }} IN (
        SELECT {{ bk_column }} 
        FROM {{ this }} 
        WHERE OMD_CURRENT_RECORD_INDICATOR = 'Y' 
        GROUP BY {{ bk_column }} 
        HAVING COUNT(*) > 1
    )
    AND OMD_LOAD_DATETIME < (
        SELECT MAX(OMD_LOAD_DATETIME) 
        FROM {{ this }} t2 
        WHERE t2.{{ bk_column }} = {{ this }}.{{ bk_column }}
    )
  {% endif %}
{% endmacro %}
