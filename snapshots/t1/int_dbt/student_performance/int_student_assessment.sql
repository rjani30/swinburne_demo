{% snapshot int_student_assessment %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="id_student || '-' || id_assessment",
      strategy='check',
      check_cols=['omd_hash_full_record']
    )
}}

{# 1. Handle First-Run High Water Mark #}
{%- set target_relation = adapter.get_relation(database=this.database, schema=this.schema, identifier=this.identifier) -%}

{%- set last_run_ts -%}
    {%- if target_relation is not none -%}
        (SELECT coalesce(max(OMD_LOAD_DATETIME), '1900-01-01') FROM {{ this }})
    {%- else -%}
        '1900-01-01'
    {%- endif -%}
{%- endset -%}

{# 2. Deduplicate Student Assessment Scores #}
WITH deduplicated_scores AS (
    SELECT * FROM (
        SELECT 
            sas.*,
            ROW_NUMBER() OVER (
                PARTITION BY sas.id_student, sas.id_assessment 
                ORDER BY sas.OMD_LOAD_DATETIME DESC
            ) as rnk
        FROM {{ ref('src_hist_oulad_studentassessment') }} sas
        WHERE sas.OMD_CURRENT_RECORD_INDICATOR = 'Y'
          AND sas.OMD_LOAD_DATETIME > {{ last_run_ts }}
    ) WHERE rnk = 1
),

{# 3. Deduplicate Assessment Definitions (Metadata) #}
deduplicated_defs AS (
    SELECT * FROM (
        SELECT 
            ad.*,
            ROW_NUMBER() OVER (
                PARTITION BY ad.id_assessment 
                ORDER BY ad.OMD_LOAD_DATETIME DESC
            ) as rnk
        FROM {{ ref('src_hist_oulad_assessments') }} ad
        WHERE ad.OMD_CURRENT_RECORD_INDICATOR = 'Y'
    ) WHERE rnk = 1
)

{# 4. Final Join and Hash #}
SELECT
    s.id_student,
    s.id_assessment,
    d.code_module,
    d.code_presentation,
    s.date_submitted,
    s.is_banked,
    s.score,
    
    -- Composite hash to detect changes in either the score or the assessment metadata
    md5(concat(
        coalesce(s.omd_hash_full_record, 'null_s'), 
        coalesce(d.omd_hash_full_record, 'null_d')
    )) AS omd_hash_full_record,
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    s.OMD_FILE_NAME,
    s.OMD_RECORD_SOURCE
FROM deduplicated_scores s
INNER JOIN deduplicated_defs d 
    ON s.id_assessment = d.id_assessment

{% endsnapshot %}