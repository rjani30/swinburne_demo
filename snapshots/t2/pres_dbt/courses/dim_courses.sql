{{
    config(
      materialized='table',
      schema='PRES_DBT',
      unique_key='course_sk'
    )
}}

SELECT
    course_sk,
    course_bk,
    code_module, -- Identifier for the module
    code_presentation, -- Presentation identifier (Year + B/J)
    length, -- Length of the module-presentation in days
    
    -- Including the hash for auditing/traceability back to history
    OMD_HASH_FULL_RECORD,
    
    current_timestamp() AS OMD_LOAD_DATETIME
FROM {{ ref('int_courses') }}
-- Filter for only the latest active record from the snapshot
WHERE dbt_valid_to IS NULL