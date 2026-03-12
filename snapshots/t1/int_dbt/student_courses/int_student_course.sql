{% snapshot int_student_course %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="id_student || '-' || code_module || '-' || code_presentation",
      strategy='check',
      -- Check against the combined hash of both source tables
      check_cols=['omd_hash_full_record'],
    )
}}

with student_info as (
    select * from {{ ref('src_hist_oulad_studentinfo') }}
    where OMD_CURRENT_RECORD_INDICATOR = 'Y'
),
registration as (
    select * from {{ ref('src_hist_oulad_studentregistration') }}
    where OMD_CURRENT_RECORD_INDICATOR = 'Y'
)

select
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
    
    -- Create a composite hash to detect changes across both joined tables
    md5(concat(
        coalesce(r.omd_hash_full_record, 'null_reg'), 
        coalesce(s.omd_hash_full_record, 'null_info')
    )) as omd_hash_full_record,
    
    current_timestamp() AS OMD_LOAD_DATETIME
from registration r
left join student_info s 
    on r.id_student = s.id_student 
    and r.code_module = s.code_module 
    and r.code_presentation = s.code_presentation

{% endsnapshot %}