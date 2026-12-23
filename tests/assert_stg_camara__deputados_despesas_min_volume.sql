-- Falha se a tabela tiver volume suspeito (ingestão parcial)
select count(*) as linhas
from {{ ref('stg_camara__deputados_despesas') }}
having count(*) < 750000

