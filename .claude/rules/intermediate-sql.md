---
paths:
  - "models/**/intermediate/**/*.sql"
---

# SQL standard for intermediate models (dbt)

## Role of the layer
- Every mart has an intermediate model behind it: `stg` → `int` → `marts`, even when there is little logic.
- Business rules and heavy transformations live here: joins, aggregations, unpivots, derived columns.
- Surrogate keys are always generated here, never in staging or marts.
- Reads only `ref()` of staging models, other intermediate models or seeds, never `source()` or marts. Seeds hold mappings maintained by hand that the source does not have, such as the region of a state.

## Names and location
- `int_camara__<subject>_<entity>` (`int_camara__partidos_partidos`), in `models/camara/<subject>/intermediate/`.
- The database is `dataplatform-camara-{env}-db-intermediate`, set by `+schema: intermediate` for each subject in `dbt_project.yml`: a new subject folder needs the entry there, never `config()` in the model. On the `ci` target every layer goes to the pull request database.
- Dimensions that belong to no single subject (calendar, state) go in `models/camara/comum/`, and `comum` is their `<subject>`.

## Formatting
- Same as staging (`staging-sql.md`): lowercase, 4 spaces, one field per line with leading commas, no `config()`, one newline at the end.

## Structure
One import CTE per `ref()`, named after the referenced model → transformation CTEs → a CTE named after the model, followed by `select *`.

```sql
with
    stg_camara__partidos_ids as (
        select *
        from {{ ref("stg_camara__partidos_ids") }}
    )

    , int_camara__partidos_partidos as (
        select
            {{ dbt_utils.generate_surrogate_key(["id_partido"]) }} as sk_partido
            , id_partido
            , sigla
            , nome
            , ingestion_date
        from stg_camara__partidos_ids
    )

select *
from int_camara__partidos_partidos
```

## Keys
- Every model, dimension or fact, has `sk_<entity>` for its own grain, as the first column, built with `dbt_utils.generate_surrogate_key` from the natural key (all its columns when composite).
- A fact keeps both `sk_` and `id_` for each dimension it points to. Get the `sk_` with a `left join` to the dimension's intermediate model.
- When there is no match, the `sk_` stays null: do not drop the row (`inner join`) or invent a placeholder member.
- A join must not change the grain of the model.

## History
- Current state only (SCD type 1): a dimension has one row per entity. No dbt snapshots and no validity columns.
- History that matters becomes its own fact or table.

## Columns
- Keep the staging names by default. Renaming to a business-friendly name is allowed but not required; when done, it happens here, not in marts.
- ID and date naming follow `staging-sql.md`.
- Computed columns have an explicit cast.
- `ingestion_date` is the last column. After a join or aggregation, say in the column description which one it is.

## DO and DON'T

```sql
/* DO: keep the fact row even without a matching dimension */
from votos
left join deputados
    on votos.id_deputado = deputados.id_deputado

/* DON'T: silently loses votes */
from votos
inner join deputados
    on votos.id_deputado = deputados.id_deputado
```

```sql
/* DO */
from {{ ref("stg_camara__partidos_ids") }}

/* DON'T: intermediate reading raw or marts */
from {{ source("partidos", "partidos__ids") }}
from {{ ref("dim_partidos") }}
```
