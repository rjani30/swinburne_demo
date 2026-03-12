{{
    config(
      materialized='table',
      schema='PRES_DBT',
      unique_key="id_student || '-' || id_assessment"
    )
}}

with int_assessment as (
    -- Get the most recent version of integrated student performance data
    select * from {{ ref('int_student_assessment') }}
    where dbt_valid_to is null
),

-- Since dim_students, dim_courses, and dim_assessments were converted to 
-- tables containing only 'active' records in previous steps, we no longer 
-- need the dbt_valid_to filter here.

dim_students as (
    select student_sk, id_student 
    from {{ ref('dim_students') }}
),

dim_courses as (
    select course_sk, code_module, code_presentation 
    from {{ ref('dim_courses') }}
),

dim_assessments as (
    select assessment_sk, id_assessment 
    from {{ ref('dim_assessments') }}
)

select
    -- Star Schema Dimension Keys
    s.student_sk,
    c.course_sk,
    a.assessment_sk,
    
    -- Natural Keys kept for traceability (Degenerate Dimensions)
    ia.id_student,
    ia.id_assessment,
    
    -- Measures and Metrics
    ia.score,           -- The student's mark (0-100) 
    ia.date_submitted,  -- Days since start of module
    ia.is_banked,       -- Flag for credit transfer
    
    -- Business Logic derived from OULAD standards: Score lower than 40 is a Fail
    case 
        when ia.score >= 40 then 'Pass' 
        else 'Fail' 
    end as pass_fail_status, 
    
    ia.omd_hash_full_record, -- Fingerprint for auditing
    current_timestamp() AS OMD_LOAD_DATETIME
from int_assessment ia
left join dim_students s 
    on ia.id_student = s.id_student
left join dim_courses c 
    on ia.code_module = c.code_module 
    and ia.code_presentation = c.code_presentation
left join dim_assessments a 
    on ia.id_assessment = a.id_assessment