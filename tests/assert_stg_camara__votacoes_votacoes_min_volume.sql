{{ config(severity='error' if target.name == 'prod' else 'warn') }}

/*
Author: Damodara Barbosa
Date: 2026-12-24
Fails if the model has a suspicious volume (partial coverage).
Outside prod it only warns, because staging reads a sample of the raw
*/
select count(*) as linhas
from {{ ref('stg_camara__votacoes_votacoes') }}
having count(*) < 1000
