{% test unique_combination(model, columns) %}

-- Falha se a combinação de colunas (chave composta) se repetir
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
