{% snapshot int_student_course %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="id_student || '-' || code_module || '-' || code_presentation",
      strategy='check',
      check_cols=['omd_hash_full_record']
    )
}}

{# 1. Check if the table exists to avoid 'Table not found' on first run #}
{%- set target_relation = adapter.get_relation(database=this.database, schema=this.schema, identifier=this.identifier) -%}

{%- set last_run_ts -%}
    {%- if target_relation is not none -%}
        (SELECT coalesce(max(OMD_LOAD_DATETIME), '1900-01-01') FROM {{ this }})
    {%- else -%}
        '1900-01-01'
    {%- endif -%}
{%- endset -%}

WITH registration_delta AS (
    -- Identify which enrollments had a registration change since the last run
    SELECT DISTINCT id_student, code_module, code_presentation
    FROM {{ ref('src_hist_oulad_studentregistration') }}
    WHERE OMD_LOAD_DATETIME > {{ last_run_ts }}
),

info_delta AS (
    -- Identify which students had an info change since the last run
    SELECT DISTINCT id_student, code_module, code_presentation
    FROM {{ ref('src_hist_oulad_studentinfo') }}
    WHERE OMD_LOAD_DATETIME > {{ last_run_ts }}
),

changed_keys AS (
    -- Master list of business keys that need processing in this run
    SELECT id_student, code_module, code_presentation FROM registration_delta
    UNION
    SELECT id_student, code_module, code_presentation FROM info_delta
),

{# 2. Pull the FULL CURRENT STATE only for the keys that changed #}
registration AS (
    SELECT r.* FROM {{ ref('src_hist_oulad_studentregistration') }} r
    INNER JOIN changed_keys ck 
        ON r.id_student = ck.id_student 
        AND r.code_module = ck.code_module 
        AND r.code_presentation = ck.code_presentation
    WHERE r.OMD_CURRENT_RECORD_INDICATOR = 'Y'
),

student_info AS (
    SELECT s.* FROM {{ ref('src_hist_oulad_studentinfo') }} s
    INNER JOIN changed_keys ck 
        ON s.id_student = ck.id_student 
        AND s.code_module = ck.code_module 
        AND s.code_presentation = ck.code_presentation
    WHERE s.OMD_CURRENT_RECORD_INDICATOR = 'Y'
)

SELECT
    r.registration_sk,
    r.registration_bk,
    s.student_sk,
    s.student_bk,
    r.id_student,
    r.code_module,
    r.code_presentation,
    s.gender,
    s.region,
    s.highest_education,
    s.age_band,
    r.date_registration,
    r.date_unregistration,
    s.final_result,
    
    -- Composite hash to detect changes across both joined tables
    md5(concat(
        coalesce(r.omd_hash_full_record, 'null_reg'), 
        coalesce(s.omd_hash_full_record, 'null_info')
    )) as omd_hash_full_record,
    
    current_timestamp() AS OMD_LOAD_DATETIME
FROM registration r
LEFT JOIN student_info s 
    ON r.id_student = s.id_student 
    AND r.code_module = s.code_module 
    AND r.code_presentation = s.code_presentation

{% endsnapshot %}