# Quick Start - dbt + Athena

## Getting started

```bash
cd /home/damodarabarbosa/projetos/camara-senado-data-transformation
source .venv/bin/activate
source .env
dbt debug      # expected: All checks passed!
dbt ls
```

## Create a staging model

1. Declare the raw table in `models/camara/<subject>/staging/<subject>.yml` (columns and types; draft it with `python scripts/infer_columns.py sample.json`) and check the manifest with `python scripts/check_sources.py --allow-missing`.
2. Create the table in Glue (prod target only): `dbt run-operation create_raw_tables --target prod --args '{select: <bundle>__<name>}'`.
3. Create `models/camara/<subject>/staging/stg_camara__<bundle>_<name>.sql` using `{{ source('<subject>', '<bundle>__<name>') }}`. Use `stg_camara__partidos_ids.sql` as a reference: dedup by key, keeping the record with the latest `ingestion_date`.
4. Run: `dbt build --select stg_camara__<bundle>_<name>`.

The subject tag (`camara`, `<subject>`) comes from `dbt_project.yml` based on the folder; there is no need to declare it in the model.

## Useful commands

| Command | What it does |
|---|---|
| `dbt run` | Runs all models |
| `dbt run --select tag:votacoes` | Runs the models of one subject |
| `dbt test` | Runs the tests |
| `dbt build` | run + test in DAG order |
| `dbt compile` | Compiles the SQL without running it |
| `dbt docs generate && dbt docs serve` | Documentation at http://localhost:8000 |

## Environments

```bash
export DBT_DEFAULT_TARGET=dev    # default
export DBT_DEFAULT_TARGET=prod
```

The target defines the bucket (`dataplatform-camara-<target>-db`) and the default schema (`-staging`).

## Conventions

- `stg_camara__<bundle>_<name>`, `int_camara__<subject>_<entity>`, `fact_<events>` / `dim_<entities>` (plural)
- Always `source()` for raw data and `ref()` for other models
- `unique`/`not_null` tests on the key of each model
- Rules for each layer in `.claude/rules/`

More details: `README.md`, `SETUP.md`, `ATHENA_CONFIG.md`.
