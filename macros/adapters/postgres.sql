{% macro postgres__safe_cast_to_float(column) %}
    cast({{ column }} as double precision)
{% endmacro %}

{% macro postgres__current_timestamp_fn() %}
    now() at time zone 'utc'
{% endmacro %}

{% macro postgres__percentile_value(column, percentile) %}
    percentile_cont({{ percentile }}) within group (order by {{ column }})
{% endmacro %}
