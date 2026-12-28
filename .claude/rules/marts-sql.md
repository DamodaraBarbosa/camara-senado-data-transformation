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
- In `models/camara/<subject>/marts/`.
- The database is `dataplatform-camara-{env}-db-marts`. `+schema` is not configured in `dbt_project.yml` yet: do not work around it with `config()` in the model.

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
