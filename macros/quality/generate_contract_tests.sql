{% macro generate_contract_tests(model_name) %}
{#
    Reads the schema contract declared in vars and generates
    the appropriate test blocks for the given model.
#}
{% set contracts = var('dbt_schema_aware_pipeline', {}).get('contracts', {}) %}
{% set model_contract = contracts.get(model_name, {}) %}

{% if model_contract %}
    {% for column, rules in model_contract.items() %}
        {% if rules.get('type') == 'bounded_float' %}
            {{ dbt_schema_aware_pipeline.in_range(model_name, column, rules.min, rules.max) }}
        {% endif %}
    {% endfor %}
{% else %}
    {% do log("dbt_schema_aware_pipeline: No contract found for model '" ~ model_name ~ "'", info=true) %}
{% endif %}
{% endmacro %}
