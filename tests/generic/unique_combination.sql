{% test unique_combination(model, columns) %}

-- Falha se a combinação de colunas (chave composta) se repetir
select
    {% for column in columns %}
    {{ column }} as key_{{ loop.index }}{{ "," if not loop.last }}
    {% endfor %}
from {{ model }}
group by {% for column in columns %}{{ loop.index }}{{ ", " if not loop.last }}{% endfor %}

having count(*) > 1

{% endtest %}
