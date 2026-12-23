/*
Author: Damodara Barbosa
Date: 2026-12-23
Fails if the table has a suspicious volume (partial ingestion)
*/
select count(*) as linhas
from {{ ref('stg_camara__deputados_despesas') }}
having count(*) < 750000
