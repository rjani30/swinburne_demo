
{% snapshot int_courses %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="code_module || '-' || code_presentation",
      strategy='timestamp',
      updated_at='OMD_LOAD_DATETIME',
    )
}}

select
    course_sk,
    course_bk,
    code_module, -- Identifier for the module [cite: 3]
    code_presentation, -- Presentation identifier (Year + B/J) [cite: 4]
    length, -- Length of the module-presentation in days [cite: 5]
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_RECORD_SOURCE
from {{ ref('src_hist_oulad_courses') }}
where OMD_CURRENT_RECORD_INDICATOR = 'Y'

{% endsnapshot %}
