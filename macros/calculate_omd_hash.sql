{% macro calculate_omd_hash(columns) %}
    {#- Generate a list of columns to be hashed, casting them all to strings -#}
    md5(
        concat_ws('||', 
            {% for col in columns -%}
                coalesce(cast({{ col }} as string), '_dbt_utils_surrogate_key_null_')
                {%- if not loop.last %}, {% endif %}
            {%- endfor %}
        )
    )
{% endmacro %}