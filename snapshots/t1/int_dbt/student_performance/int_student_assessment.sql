
{% snapshot int_student_assessment %}

{{
    config(

      target_schema='INT_DBT',
      unique_key="id_student || '-' || id_assessment",
      strategy='timestamp',
      updated_at='OMD_LOAD_DATETIME',
    )
}}

with assessment_hist as (
    -- Pulling current assessment scores from the history layer [cite: 52, 53]
    select * from {{ ref('src_hist_oulad_studentassessment') }}
    where OMD_CURRENT_RECORD_INDICATOR = 'Y'
),

student_course as (
    -- Joining with the existing student-course context
    select * from {{ ref('int_student_course') }}
    where dbt_valid_to is null
)

select
    ah.id_student,
    ah.id_assessment,
    sc.code_module,
    sc.code_presentation,
    ah.date_submitted, -- Date relative to the start of the module [cite: 57]
    ah.is_banked,      -- Flag for transferred results [cite: 58]
    ah.score,           -- Range 0-100 
    current_timestamp() AS OMD_LOAD_DATETIME,
    ah.OMD_FILE_NAME,
    ah.OMD_RECORD_SOURCE
from assessment_hist ah
inner join student_course sc 
    on ah.id_student = sc.id_student
    -- Note: Assessments are linked to specific module presentations [cite: 9, 12]

{% endsnapshot %}
