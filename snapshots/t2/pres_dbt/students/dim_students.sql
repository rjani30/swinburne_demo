
{% snapshot dim_students %}

{{
    config(
      target_schema='PRES_DBT',
      unique_key="id_student || '-' || code_module || '-' || code_presentation",
      strategy='check',
      check_cols=['gender', 'region', 'highest_education', 'age_band'],
    )
}}

select
    registration_sk,
    registration_bk,
 student_sk,
 student_bk,
    id_student,
    code_module,
    code_presentation,
    gender,
    region,
    highest_education,
    age_band,
    date_registration,
    date_unregistration,
    final_result,
    current_timestamp() AS OMD_LOAD_DATETIME
from {{ ref('int_student_course') }}

{% endsnapshot %}
