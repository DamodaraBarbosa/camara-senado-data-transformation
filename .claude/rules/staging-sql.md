---
paths:
  - "models/**/staging/**/*.sql"
---

# SQL standard for staging models (dbt)

## Formatting
- Lowercase keywords, 4-space indentation, one blank line between CTEs.
- One field per line, with leading commas. Applies to `select`, `partition by`, `order by` and `group by`.
- Clause with more than one field: the keyword stands alone and every field goes on the lines below. With a single field, keep it on one line (`partition by id_orgao`).
- Function arguments are not broken into lines (`coalesce(a, b)`, `json_extract_scalar(item, '$.cod')`).
- The file ends with a single newline.
- No `config()` in the model: materialization lives in `dbt_project.yml`.
- Comments go above the CTE and follow `sql-comments.md`.

## Structure
CTEs `source` → `ranked_source` → `dedup_source` → a CTE named after the model, followed by `select *`.

```sql
with
    source as (
        select *
        from {{ source('partidos', 'partidos__membros') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idpartido
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__partidos_membros as (
        select
            cast(id as bigint) as id_deputado
            , cast(nome as varchar) as nome
            , cast(idpartido as bigint) as id_partido
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__partidos_membros
```

- `source` ends with `{{ raw_sample_filter() }}`, or `{{ raw_sample_filter('and') }}` after an existing `where`: outside prod only recent partitions are read.
- Dedup keeps the record with the latest `ingestion_date`. Extra CTEs (unpacking JSON, picking the latest snapshot) go before `ranked_source`.

## Final CTE
- Every column has an explicit cast, even when the type is already right. `ingestion_date` comes last and has no cast.
- Column order follows the source.
- Names in `snake_case`. Struct fields are flattened with the struct as prefix (`relator.nome` → `relator_nome`).

| Value in raw | In staging |
|---|---|
| string | `cast(x as varchar)` |
| bigint, double, boolean | `cast` to the same type |
| string holding an integer | `try_cast(x as bigint)` |
| date string with no relevant time | `try(cast(x as date))` |
| datetime string, target `date` | `try(cast(from_iso8601_timestamp(x) as date))` |
| datetime string, target `timestamp` | `try(cast(from_iso8601_timestamp(x) as timestamp))` |

## IDs
- Always `id_<entity>`, including the model's own key. Never `id` or `<entity>_id`.
- The entity is the one the value identifies, not the subject of the model: in `partidos_membros`, `id` is `id_deputado`.
- In structs, the prefix moves to the end: `relator.id` → `id_relator`; `relator.idlegislatura` → `id_legislatura_relator`.
- Name a column `id_<entity>` only if it holds the identifier (a start year, for instance, does not).
- Codes of lookup tables stay as `cod`.

## Dates
- `timestamp` for record metadata (when something was registered, opened or updated) and for times that are part of the information (event start and end, proposition submission). The name contains `data_hora`.
- Everything else is `date`, named `data_*` (or `<prefix>_data_*`).
- If converting to `date` would drop filled-in times, tell the user.

## DO and DON'T

### Commas and line breaks
```sql
-- DO
partition by
    id
    , idpartido
order by ingestion_date desc

-- DON'T: several fields on one line, or trailing commas
partition by id, idpartido
select
    cast(nome as varchar) as nome,
    cast(uri as varchar) as uri
```

### Explicit casts
```sql
-- DO: cast even when raw already has the type; ingestion_date is the exception
cast(nome as varchar) as nome
, try_cast(idlegislatura as bigint) as id_legislatura  -- raw is a string
, ingestion_date

-- DON'T
nome
, cast(idlegislatura as bigint) as id_legislatura  -- raw is a string: a bad value breaks the query
```

### ID names
```sql
-- DO (model partidos_membros: each row is a deputy)
cast(id as bigint) as id_deputado
, cast(idpartido as bigint) as id_partido
, cast(deputado_.idlegislatura as bigint) as id_legislatura_deputado

-- DON'T
cast(id as bigint) as id                      -- which entity?
, cast(id as bigint) as id_partido            -- named after the model, not after the value
, cast(deputado_.id as bigint) as deputado_id -- entity before id
```

### Dates
```sql
-- DO
try(cast(datainicio as date)) as data_inicio                                                -- only the day matters
, try(cast(from_iso8601_timestamp(datahorainicio) as timestamp)) as data_hora_inicio        -- event start
, try(cast(from_iso8601_timestamp(dataregistrovoto) as timestamp)) as data_hora_registro_voto  -- record metadata

-- DON'T
try(cast(from_iso8601_timestamp(datahorainicio) as date)) as data_hora_inicio  -- loses the time, name says otherwise
, try(cast(from_iso8601_timestamp(dataregistrovoto) as timestamp)) as data_registro_voto  -- timestamp without data_hora
```

### Deduplication
```sql
-- DO: keep the latest version of each key
, row_number() over (
    partition by id
    order by ingestion_date desc
) as row_num

-- DON'T: distinct keeps every version that differs in any column
select distinct *
from source
```

### Final CTE
```sql
-- DO: list every column
, stg_camara__blocos_ids as (
    select
        cast(id as varchar) as id_bloco
        , cast(nome as varchar) as nome
        , ingestion_date
    from dedup_source
)

-- DON'T: row_num and raw names leak into the table
, stg_camara__blocos_ids as (
    select *
    from dedup_source
)
```

### Scope of staging
```sql
-- DO: join only to pick rows of the model's own source
select source.*
from source
inner join ranked_files
    on source.file_path = ranked_files.file_path

-- DON'T: enrich with another model or apply business rules
select *
from dedup_source
left join {{ ref('stg_camara__partidos_ids') }} as partidos
    on dedup_source.idpartido = partidos.id_partido
where situacao = 'Exercício'
```

### Configuration
```sql
-- DON'T: materialization belongs in dbt_project.yml
{{ config(materialized='table') }}
```

### Comments
```sql
/* DO: English, with author and date, explaining why */
/*
Author: Damodara Barbosa
Date: 2026-12-23
Items may change order between ingestions: only the latest agenda of each event counts
*/

-- DON'T: line comment that repeats what the code says
-- Removes duplicates
```

### Refactoring
- **DO** compare row count and checksum before and after:
  ```sql
  select
      count(*)
      , checksum(row(id_bloco, nome, ingestion_date))
  from stg_camara__blocos_ids
  ```
- **DO** tell the user what breaks when a column is renamed or changes type, e.g. "queries using `deputado_id` will fail".
- **DON'T** treat a successful `dbt build` as proof that the data did not change.

### End of file
- **DO** end with exactly one newline: the editor shows one empty line.
- **DON'T** leave an extra blank line (`\n\n`).
