{% snapshot dim_assessments %}

{{
    config(

      target_schema='PRES_DBT',
      unique_key='assessment_sk',
      strategy='check',
      check_cols=['assessment_type', 'date', 'weight'],
    )
}}

select
    assessment_sk,
    id_assessment,
    code_module,
    code_presentation,
    assessment_type,
    date,
    weight,
    current_timestamp() AS OMD_LOAD_DATETIME
from {{ ref('int_assessments') }}
where dbt_valid_to is null

{% endsnapshot %}