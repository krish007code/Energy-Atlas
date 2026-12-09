{% test value_rule(model, column_name, condition) %}

select *
from {{ model }}
where not coalesce(({{ condition }}), false)

{% endtest %}

{% test unique_pair(model, first_column, second_column) %}

select
    {{ first_column }},
    {{ second_column }},
    count(*) as row_count
from {{ model }}
group by {{ first_column }}, {{ second_column }}
having count(*) > 1

{% endtest %}
