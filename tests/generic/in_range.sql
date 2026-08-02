{% test in_range(model, column_name, min_value, max_value) %}

select {{ column_name }}
from {{ model }}
where
    {{ dbt_schema_aware_pipeline.safe_cast_to_float(column_name) }} < {{ min_value }}
    or {{ dbt_schema_aware_pipeline.safe_cast_to_float(column_name) }} > {{ max_value }}

{% endtest %}
