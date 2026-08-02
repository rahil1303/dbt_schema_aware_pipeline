{% macro safe_cast_to_float(column) %}
    {{ return(adapter.dispatch('safe_cast_to_float', 'dbt_schema_aware_pipeline')(column)) }}
{% endmacro %}

{% macro default__safe_cast_to_float(column) %}
    cast({{ column }} as float)
{% endmacro %}

{% macro current_timestamp_fn() %}
    {{ return(adapter.dispatch('current_timestamp_fn', 'dbt_schema_aware_pipeline')()) }}
{% endmacro %}

{% macro default__current_timestamp_fn() %}
    current_timestamp
{% endmacro %}

{% macro percentile_value(column, percentile) %}
    {{ return(adapter.dispatch('percentile_value', 'dbt_schema_aware_pipeline')(column, percentile)) }}
{% endmacro %}

{% macro default__percentile_value(column, percentile) %}
    percentile_cont({{ percentile }}) within group (order by {{ column }})
{% endmacro %}
