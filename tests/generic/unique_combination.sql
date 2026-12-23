{% test unique_combination(model, columns) %}

/*
Author: Damodara Barbosa
Date: 2026-12-23
Fails if the column combination (composite key) repeats
*/
select
    {% for column in columns %}
    {{ "," if not loop.first }} {{ column }} as key_{{ loop.index }}
    {% endfor %}
from {{ model }}
group by
    {% for column in columns %}
    {{ "," if not loop.first }} {{ loop.index }}
    {% endfor %}

having count(*) > 1

{% endtest %}
