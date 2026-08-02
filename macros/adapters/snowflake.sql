{% macro snowflake__safe_cast_to_float(column) %}
    try_cast({{ column }} as float)
{% endmacro %}

{% macro snowflake__current_timestamp_fn() %}
    convert_timezone('UTC', current_timestamp())
{% endmacro %}

{% macro snowflake__percentile_value(column, percentile) %}
    percentile_cont({{ percentile }}) within group (order by {{ column }})
{% endmacro %}
