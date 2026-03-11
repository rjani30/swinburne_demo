
{% macro store_test_results(results) %}
  {%- set test_results = [] -%}
  
  {%- for result in results -%}
    {# Filter for test nodes only #}
    {%- if result.node.resource_type == 'test' -%}
      {%- set status = result.status -%}
      {%- set test_name = result.node.name -%}
      {%- set model_name = result.node.attached_node if result.node.attached_node else 'N/A' -%}
      
      {%- do test_results.append("('" ~ test_name ~ "', '" ~ model_name ~ "', '" ~ status ~ "', CURRENT_TIMESTAMP())") -%}
    {%- endif -%}
  {%- endfor -%}

  {# Only execute if the list is not empty #}
  {%- if test_results | length > 0 -%}
    {% set insert_query %}
      INSERT INTO edh_sandbox.OMD.DBT_TEST_RESULTS (test_name, model_name, status, execution_time)
      VALUES {{ test_results | join(', ') }};
    {% endset %}
    
    {% do run_query(insert_query) %}
    {{ log("Successfully recorded " ~ test_results | length ~ " test results to OMD.DBT_TEST_RESULTS", info=True) }}
  {%- else -%}
    {{ log("No test results found to record.", info=True) }}
  {%- endif -%}
{% endmacro %}
