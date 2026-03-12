{% snapshot int_student_assessment %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="id_student || '-' || id_assessment",
      strategy='check',
      -- Check against the unified hash representing this students specific performance record
      check_cols=['omd_hash_full_record']
    )
}}

with assessment_hist as (
    -- Pulling current assessment scores from the history layer
    select * from {{ ref('src_hist_oulad_studentassessment') }}
    where OMD_CURRENT_RECORD_INDICATOR = 'Y'
),

student_course as (
    -- Joining with the existing student-course context snapshot
    select * from {{ ref('int_student_course') }}
    where dbt_valid_to is null
)

select
    ah.id_student,
    ah.id_assessment,
    sc.code_module,
    sc.code_presentation,
    ah.date_submitted, -- Date relative to start
    ah.is_banked,      -- Flag for transferred results
    ah.score,           -- Range 0-100
    
    -- Composite hash: Detects changes in score attributes OR student enrollment context
    md5(concat(
        coalesce(ah.omd_hash_full_record, 'null_ah'), 
        coalesce(sc.omd_hash_full_record, 'null_sc')
    )) as omd_hash_full_record,
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    ah.OMD_FILE_NAME,
    ah.OMD_RECORD_SOURCE
from assessment_hist ah
inner join student_course sc 
    on ah.id_student = sc.id_student
    -- Ensures the assessment is joined to the correct module instance

{% endsnapshot %}