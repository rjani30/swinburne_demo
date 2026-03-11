
{% snapshot dim_vle %}

{{
    config(
      target_schema='PRES_DBT',
      unique_key='id_site',
      strategy='check',
      check_cols=['activity_type', 'week_from', 'week_to'],
    )
}}

SELECT
    -- Generate descriptive surrogate key for the warehouse
    vle_sk, 
    id_site,
    code_module,
    code_presentation,
    activity_type,
    week_from,
    week_to,
    OMD_LOAD_DATETIME
FROM {{ ref('int_student_vle_interactions') }}
where dbt_valid_to is null

{% endsnapshot %}
