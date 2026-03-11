
{% snapshot int_student_vle_interactions %}

{{
    config(

      target_schema='INT_DBT',
      unique_key="id_student || '-' || id_site || '-' || code_module || '-' || code_presentation",
      strategy='timestamp',
      updated_at='OMD_LOAD_DATETIME',
    )
}}

SELECT
    -- Natural Keys
    sv.student_vle_sk,
    sv.student_vle_bk,
    v.vle_sk,
    v.vle_bk,
    sv.id_student,
    sv.id_site,
    sv.date,
    sv.code_module,
    sv.code_presentation,
    
    -- Descriptive Context
    v.activity_type,
    v.week_from,
    v.week_to,
    -- Metrics
    sv.sum_click,
    
    -- Metadata
    sv.OMD_LOAD_DATETIME,
    sv.OMD_RECORD_SOURCE
FROM {{ ref('src_hist_oulad_studentvle') }} sv
LEFT JOIN {{ ref('src_hist_oulad_vle') }} v 
    ON sv.id_site = v.id_site
WHERE sv.OMD_CURRENT_RECORD_INDICATOR = 'Y'

{% endsnapshot %}
