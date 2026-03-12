{% snapshot int_assessments %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="id_assessment",
      strategy='timestamp',
      updated_at='OMD_LOAD_DATETIME',
    )
}}

select
    assessment_bk,
    assessment_sk,
    id_assessment, -- Identification number of the assessment [cite: 13]
    code_module, -- Module identification code [cite: 11]
    code_presentation, -- Presentation identification code [cite: 12]
    assessment_type, -- TMA, CMA, or Final Exam [cite: 14]
    date, -- Final submission date in days relative to start [cite: 15]
    weight, -- Weight of the assessment in % [cite: 17]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_RECORD_SOURCE
from {{ ref('src_hist_oulad_assessments') }}
where OMD_CURRENT_RECORD_INDICATOR = 'Y'

{% endsnapshot %}