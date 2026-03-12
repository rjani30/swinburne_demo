{{
    config(
      materialized='table',
      schema='PRES_DBT',
      unique_key='assessment_sk'
    )
}}

SELECT
    assessment_sk,
    id_assessment, -- Identification number of the assessment
    code_module, -- Module identification code
    code_presentation, -- Presentation identification code
    assessment_type, -- TMA, CMA, or Final Exam
    date, -- Final submission date relative to start
    weight, -- Weight of the assessment in %
    
    -- Maintain the hash for traceability if needed
    OMD_HASH_FULL_RECORD,
    
    current_timestamp() AS OMD_LOAD_DATETIME
FROM {{ ref('int_assessments') }}
-- Filter for only the current, active records in the snapshot
WHERE dbt_valid_to IS NULL