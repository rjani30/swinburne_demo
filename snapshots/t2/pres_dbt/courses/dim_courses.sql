{% snapshot dim_courses %}

{{
    config(
      target_schema='PRES_DBT',
      unique_key='course_sk',
      strategy='check',
      check_cols=['length'],
    )
}}

select
course_sk,
    code_module,
    code_presentation,
    length,
    current_timestamp() AS OMD_LOAD_DATETIME
from {{ ref('int_courses') }}
where dbt_valid_to is null

{% endsnapshot %}