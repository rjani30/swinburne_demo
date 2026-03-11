{% snapshot fact_student_performance %}

{{
    config(

      target_schema='PRES_DBT',
      unique_key="id_student || '-' || id_assessment",
      strategy='timestamp',
      updated_at='OMD_LOAD_DATETIME',
    )
}}

with int_assessment as (
    -- Get the most recent version of integrated assessment data
    select * from {{ ref('int_student_assessment') }}
    where dbt_valid_to is null
),

dim_students as (
    -- Link to student demographics
    select student_sk, id_student 
    from {{ ref('dim_students') }} 
    where dbt_valid_to is null
),

dim_courses as (
    -- Link to course/module presentation details
    select course_sk, code_module, code_presentation 
    from {{ ref('dim_courses') }} 
    where dbt_valid_to is null
),

dim_assessments as (
    -- Link to assessment metadata (type, weight, etc.)
    select assessment_sk, id_assessment 
    from {{ ref('dim_assessments') }} 
    where dbt_valid_to is null
)

select
    -- Star Schema Dimension Keys
    s.student_sk,
    c.course_sk,
    a.assessment_sk,
    
    -- Natural Keys kept for traceability (Degenerate Dimensions)
    ia.id_student,
    ia.id_assessment,
    
    -- Measures and Metrics [cite: 59, 60]
    ia.score,           -- The student's mark (0-100) 
    ia.date_submitted,  -- Days since start of module [cite: 57]
    ia.is_banked,       -- Flag for credit transfer [cite: 58]
    
    -- Business Logic derived from OULAD standards 
    case 
        when ia.score >= 40 then 'Pass' 
        else 'Fail' 
    end as pass_fail_status, -- Score lower than 40 is a Fail 
    
    ia.OMD_LOAD_DATETIME::TIMESTAMP as OMD_LOAD_DATETIME
from int_assessment ia
left join dim_students s 
    on ia.id_student = s.id_student
left join dim_courses c 
    on ia.code_module = c.code_module 
    and ia.code_presentation = c.code_presentation
left join dim_assessments a 
    on ia.id_assessment = a.id_assessment

{% endsnapshot %}