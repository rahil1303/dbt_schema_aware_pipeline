{% test completeness_above(model, column_name, threshold=0.95) %}

with completeness as (
    select
        count({{ column_name }}) * 1.0 / nullif(count(*), 0) as completeness_ratio
    from {{ model }}
)

select completeness_ratio
from completeness
where completeness_ratio < {{ threshold }}

{% endtest %}
