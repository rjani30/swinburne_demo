
{% snapshot dim_students %}

{{
    config(
      target_schema='PRES_DBT',
      unique_key='id_student',
      strategy='check',
      check_cols=['gender', 'region', 'highest_education', 'age_band'],
    )
}}

select
    {{ generate_sk(['id_student']) }} as student_sk,
    id_student,
    gender,
    region,
    highest_education,
    age_band,
    OMD_LOAD_DATETIME
from {{ ref('int_student_course') }}

{% endsnapshot %}
