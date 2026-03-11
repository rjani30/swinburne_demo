
{% macro generate_sk(column_names) %}
    md5(concat({{ column_names | join(", '|', ") }}))
{% endmacro %}

{% macro generate_bk(column_name) %}
    {{ column_name }}
{% endmacro %}
