---
paths:
  - "models/**/marts/**/*.sql"
---

# SQL standard for marts models (dbt)

## Role of the layer
- A mart only selects and orders columns from **one** intermediate model.
- No joins, aggregations, filters, calculations, renames or surrogate keys: if one is needed, it goes to the intermediate model.

## Names and location
- `dim_<entities>` for dimensions and `fact_<events>` for facts, with the entity in Portuguese and in the plural: `dim_partidos`, `fact_votos`.
- `bridge_<entities>_<entities>` for many-to-many links between two dimensions: `bridge_deputados_profissoes`. It follows the same rules as facts.
- In `models/camara/<subject>/marts/`.
- The database is `dataplatform-camara-{env}-db-marts`, set by `+schema: marts` for each subject in `dbt_project.yml`: a new subject folder needs the entry there, never `config()` in the model. On the `ci` target every layer goes to the pull request database.
- Dimensions that belong to no single subject (calendar, state) go in `models/camara/comum/`, and `comum` is their `<subject>`.

## Formatting
- Same as staging (`staging-sql.md`): lowercase, 4 spaces, one field per line with leading commas, no `config()`, one newline at the end.

## Structure
An import CTE named after the intermediate model → a CTE named after the mart, listing every column → `select *`.

```sql
with
    int_camara__partidos_partidos as (
        select *
        from {{ ref("int_camara__partidos_partidos") }}
    )

    , dim_partidos as (
        select
            sk_partido
            , id_partido
            , sigla
            , nome
            , ingestion_date
        from int_camara__partidos_partidos
    )

select *
from dim_partidos
```

## Columns
- Same names as in the intermediate model.
- Order: own `sk_`, own `id_`, then the rest; `ingestion_date` is always present and last.
- Facts carry both `sk_` and `id_` of each dimension.

## DO and DON'T

```sql
/* DO: list the columns */
select
    sk_partido
    , sigla

/* DON'T: every column of the intermediate model leaks into the mart */
select *
from int_camara__partidos_partidos
```

```sql
/* DON'T: join and business rule in a mart */
from int_camara__partidos_partidos
left join int_camara__deputados_deputados
    on ...
where status_situacao = 'Ativo'
```

## Renaming a mart
Tell the user what breaks: queries using the old name, and the old table that stays in Athena without new data.
