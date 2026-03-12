{% snapshot int_courses %}

{{
    config(
      target_schema='INT_DBT',
      unique_key="code_module || '-' || code_presentation",
      strategy='check',
      check_cols=['OMD_HASH_FULL_RECORD'], -- Leverages the pre-calculated hash to detect variance
    )
}}

select
    course_sk,
    course_bk,
    code_module, -- Identifier for the module
    code_presentation, -- Presentation identifier (Year + B/J)
    length, -- Length of the module-presentation in days
    
    -- Include the hash so dbt can compare it against the snapshot table
    OMD_HASH_FULL_RECORD,
    
    current_timestamp() AS OMD_LOAD_DATETIME,
    OMD_RECORD_SOURCE
from {{ ref('src_hist_oulad_courses') }}
-- Ensures we only compare against the latest active version from the history layer
where OMD_CURRENT_RECORD_INDICATOR = 'Y'

{% endsnapshot %}