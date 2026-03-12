{% snapshot int_assessments %}

{{
    config(
      target_schema='INT_DBT',
      unique_key='id_assessment',
      strategy='check',
      check_cols=['OMD_HASH_FULL_RECORD']
    )
}}

select
    assessment_bk,
    assessment_sk,
    id_assessment,
    code_module,
    code_presentation,
    assessment_type,
    date,
    weight,
    OMD_HASH_FULL_RECORD,
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_RECORD_SOURCE
from {{ ref('src_hist_oulad_assessments') }}
where OMD_CURRENT_RECORD_INDICATOR = 'Y'

{% endsnapshot %}