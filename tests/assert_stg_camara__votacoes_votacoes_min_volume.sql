-- Falha se o modelo tiver volume suspeito (cobertura parcial)
select count(*) as linhas
from {{ ref('stg_camara__votacoes_votacoes') }}
having count(*) < 1000

