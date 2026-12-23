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
- Comments in Portuguese, above the CTE, only to explain why an unusual rule exists.

## Structure
CTEs `source` → `ranked_source` → `dedup_source` → a CTE named after the model, followed by `select *`.

```sql
with
    source as (
        select *
        from {{ source('partidos', 'partidos__membros') }}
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

**DO**
- Cast every column explicitly, except `ingestion_date`.
- Put one field per line, with a leading comma.
- Name every identifier `id_<entity>`, after what the value identifies.
- Dedup with `source` → `ranked_source` → `dedup_source`.
- Comment why, when a dedup key or filter is unusual.
- Check the raw values before choosing `date` or `timestamp`.
- Verify that a refactor returns the same rows as before.

**DON'T**
- Don't use trailing commas, or several fields on one line.
- Don't use `id` or `<entity>_id` as a column name.
- Don't use `select *` in the model's named CTE.
- Don't add `config()` to the model.
- Don't join other sources or models, or apply business rules. Joins and `group by` are only for deduplicating or unpacking the model's own source.
- Don't leave a blank line at the end of the file (end it with a single newline).
- Don't rename columns or change types without telling the user what breaks.
