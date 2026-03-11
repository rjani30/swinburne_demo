{% snapshot fact_student_vle_activity %}

{{
    config(
      target_schema='PRES_DBT',
      unique_key="id_student || '-' || id_site || '-' || interaction_date",
      strategy='timestamp',
      updated_at='OMD_LOAD_DATETIME',
    )
}}

WITH current_int_vle AS (
    SELECT * FROM {{ ref('int_student_vle_interactions') }}
    WHERE dbt_valid_to IS NULL
),

current_dim_students AS (
    SELECT student_sk, id_student FROM {{ ref('dim_students') }}
    WHERE dbt_valid_to IS NULL
),

current_dim_courses AS (
    SELECT course_sk, code_module, code_presentation FROM {{ ref('dim_courses') }}
    WHERE dbt_valid_to IS NULL
),

current_dim_vle AS (
    SELECT vle_sk, id_site FROM {{ ref('dim_vle') }}
    WHERE dbt_valid_to IS NULL
)

SELECT
    -- Leveraged Surrogate Keys from Dimensions
    s.student_sk,
    c.course_sk,
    v.vle_sk,
    
    -- Natural Keys (Degenerate Dimensions)
    iv.id_student,
    iv.id_site,
    iv.date AS interaction_date,
    
    -- Measure
    iv.sum_click AS total_clicks,
    
    -- Audit
    iv.OMD_LOAD_DATETIME
FROM current_int_vle iv
LEFT JOIN current_dim_students s ON iv.id_student = s.id_student
LEFT JOIN current_dim_courses c 
    ON iv.code_module = c.code_module 
    AND iv.code_presentation = c.code_presentation
LEFT JOIN current_dim_vle v ON iv.id_site = v.id_site

{% endsnapshot %}