{% test no_sudden_spikes(model, column_name, partition_by, order_by, spike_factor=2.0) %}

with ordered as (
    select
        {{ column_name }},
        lag({{ column_name }}) over (
            partition by {{ partition_by }}
            order by {{ order_by }}
        ) as prev_value
    from {{ model }}
),

spikes as (
    select *
    from ordered
    where
        prev_value is not null
        and prev_value > 0
        and {{ dbt_schema_aware_pipeline.safe_cast_to_float(column_name) }} > prev_value * {{ spike_factor }}
)

select * from spikes

{% endtest %}
