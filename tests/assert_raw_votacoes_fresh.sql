{{ config(severity='error' if target.name == 'prod' else 'warn') }}

/*
Author: Damodara Barbosa
Date: 2026-12-23
On dev it only warns, because dev ingestion is manual.
Fails if the latest raw partition is older than 8 days (or does not exist)
*/
select max(ingestion_date) as ultima_ingestao
from {{ source('votacoes', 'votacoes__votacoes') }}
having max(ingestion_date) is null
    or cast(date_parse(max(ingestion_date), '%Y-%m-%d') as date) < current_date - interval '8' day
