/*
Author: Damodara Barbosa
Date: 2026-12-23
Fails if the model has a suspicious volume (partial coverage)
*/
select count(*) as linhas
from {{ ref('stg_camara__votacoes_votacoes') }}
having count(*) < 1000
