# Câmara & Senado - Data Transformation (dbt)

Data transformation project using **dbt** with **AWS Athena** as the data warehouse.

## 📋 Prerequisites

- Python 3.8+
- Configured AWS CLI (`aws configure`)
- Access to the databases in AWS Athena

## 🚀 Local Setup

### 1. Activate the virtual environment

```bash
source .venv/bin/activate
```

### 2. Install the dependencies

```bash
pip install -r requirements.txt
dbt deps
```

### 3. Load the environment variables

```bash
source .env
```

### 4. Check the configuration

```bash
dbt debug
```

You should see a success message showing that the connection to Athena works.

---

## 📁 Project Structure

```
├── models/
│   └── camara/                          → Models by subject
│       ├── votacoes/
│       │   ├── staging/                 → Raw sources (<subject>.yml) and stg_* models
│       │   ├── intermediate/            → Transformation tables
│       │   └── marts/                   → Final tables (facts/dimensions)
│       ├── frentes/
│       │   ├── staging/
│       │   ├── intermediate/
│       │   └── marts/
│       ├── comum/                       → Dimensions shared by all subjects (no staging)
│       └── deputados/ ... (11 subjects, same structure)
├── catalog/raw_tables.json              → Manifest of the raw tables (copy from the ingestion repo)
├── scripts/                             → check_sources.py, infer_columns.py
├── tests/                               → Data quality tests
├── seeds/                               → Static data (CSVs)
├── macros/                              → Reusable macros and functions
├── snapshots/                           → Change history
├── analyses/                            → Ad-hoc analyses
├── dbt_project.yml                      → Project configuration
├── profiles.yml                         → Athena connection (⚠️ gitignored)
└── .env                                 → Environment variables (⚠️ gitignored)
```

**How it is organized:**
- **By subject**: 11 themes (blocos, deputados, despesas, eventos, frentes, grupos, legislaturas, orgaos, partidos, proposicoes, votacoes)
- **By layer**: staging → intermediate → marts (all materialized as tables)

---

## 🧊 Glue catalog of the raw layer

The dbt repository creates and versions the Glue tables of `raw/` (external JSON tables with *partition projection* on `ingestion_date`). The ingestion has no catalog step.

```bash
# Creates/recreates the raw tables declared in models/camara/<subject>/staging/<subject>.yml (DROP + CREATE; metadata only)
# Runs only on the prod target: the raw sources point at the prod raw database
dbt run-operation create_raw_tables                                 # all
dbt run-operation create_raw_tables --args '{select: votacoes__votacoes}'   # one
```

| Event | Action |
|---|---|
| New weekly ingestion (new partition) | None (partition projection) |
| Extractor added/removed | Update `catalog/raw_tables.json` and `<subject>.yml` |
| Column added/removed/type changed | Update `<subject>.yml` and run `create_raw_tables` on prod |

- Table name: `{bundle}__{name}`; data in `raw/{bundle}/{name}/ingestion_date=YYYY-MM-DD/*.json` (NDJSON).
- The bucket derives from the target (macro `raw_bucket()` → `dataplatform-camara-<target>-db`).
- `python scripts/infer_columns.py sample.json` generates a draft of the columns; review it before committing.
- `python scripts/check_sources.py` validates the sources against the manifest (`--allow-missing` during the bundle-by-bundle migration).
- All 60 tables of the manifest are declared in the `<subject>.yml` files; CI requires an exact match.
- Columns that are arrays in the API stay as `string` (JSON text): use `json_parse`/`try_cast` in staging. The SerDe returns the inner keys in lowercase.
- `orgaos__codigo_situacao` and `orgaos__situacoes_orgao` use `meta: {format: text}` and a `payload` column with the whole line: up to 2026-12-13 each file is a single JSON array, afterwards NDJSON. Staging parses both formats.
- `deputados__discursos`, `__eventos`, `__historico` and `__mandatos_externos` had no data at migration time: the columns come from the API documentation (all `string`, except ids) and must be revalidated with `infer_columns.py` once there is data.

---

## 🪫 Reading a sample outside prod

Every target reads the prod raw, which keeps one almost complete snapshot per week. Outside prod, staging reads only the partitions of the last `raw_sample_days` days (14 by default, macro `raw_sample_filter`), so dev and CI tables do not hold the whole history. To read everything:

```bash
dbt build --select stg_camara__<subject>_<name> --vars '{raw_sample_days: 0}'
```

If the ingestion stops for longer than that window, the dev tables come out empty. A push to `develop` or `main` builds only what changed since the last successful deploy of that branch, reading unchanged parents from the same environment; the weekly schedule builds everything.

A merge to `main` therefore does not reload unchanged models, and a change that dbt does not detect (see below) only reaches prod on the next schedule. If the weekly run fails, re-run it: a later merge does not rebuild what it left behind.

---

## 🐳 Image run by Airflow

The last task of the ingestion DAGs (`run_dbt_build`, in `camara-senado-data-ingestion`) runs `dbt build` on ECS Fargate with the image of this repository's `Dockerfile`.

- The `deploy` job publishes it to ECR (`dataplatform-dbt-<env>`, tags `latest` and the commit) after `dbt build` passes: `develop` → dev, `main` → prod.
- The target, bucket and workgroup come from the ECS task definition (`environments/<env>/dbt.tf` in `camara-senado-data-infra`).
- A new top-level folder that dbt needs must be added to both `Dockerfile` and `.dockerignore`.

To check the image locally, without AWS access:

```bash
docker build -t dbt-camara .
docker run --rm -e DEV_BUCKET=dataplatform-camara-dev-db dbt-camara dbt parse
```

---

## 🔁 CI on pull requests

Pull requests to `develop` run the `build` job, which builds only what changed:

1. Parses the base branch to get the "before" manifest.
2. Runs `dbt build --select state:modified+ --defer`: changed nodes and their children, reading unchanged parents from the dev tables.
3. Writes to a throwaway database (`dataplatform-camara-dev-db-ci-pr-<number>`) and drops it at the end.

The job waits for approval in the `ci` GitHub Environment. Pull requests from forks and to `main` do not run it.

| Change | What runs |
|---|---|
| Model SQL (comments included) | The model, its tests and its children |
| Test added or changed | The test only |
| Macro used by models or tests | Everything that uses it |
| `description` only | Nothing |

Not detected by dbt: changes to `generate_schema_name`, to a `var`, or to the `data_type` of a source column. A new raw source fails the job, because its table is only created in prod on merge to `main`.

To see locally what a branch would build:

```bash
git worktree add .base origin/develop
dbt deps --project-dir .base
dbt parse --target dev --project-dir .base --profiles-dir "$PWD"
dbt ls --select state:modified+ --state .base/target --resource-type model test
git worktree remove --force .base
```

---

## ⚙️ Environment Configuration

Variables in `.env` (gitignored): `DBT_DEFAULT_TARGET`, `DEV_BUCKET`, `PROD_BUCKET` (and optionally `*_REGION`, `*_WORKGROUP`).

### DEV (default)
- Bucket: `dataplatform-camara-dev-db`
- Databases: `dataplatform-camara-dev-db-{raw,staging,intermediate,marts}`

### PROD
- Bucket: `dataplatform-camara-prod-db`
- Databases: `dataplatform-camara-prod-db-{raw,staging,intermediate,marts}`

The default schema of the target is the `-staging` database. The raw sources point at prod on both targets, so dev needs read access to the prod raw database and bucket. `create_raw_tables` runs `DROP`/`CREATE` on tables and aborts if the target is not prod.

**To switch environments:**
```bash
# Switch to PROD
export DBT_DEFAULT_TARGET=prod

# Run dbt
dbt run
```

---

## 🔧 Useful Commands

### Check the connection
```bash
dbt debug
```

### Run all models
```bash
dbt run
```

### Run a specific model
```bash
dbt run --select model_name
```

### Run by tag
```bash
dbt run --select tag:votacoes
```

### Run tests
```bash
dbt test
```

### Compile SQL (without running)
```bash
dbt compile
```

### Clean temporary files
```bash
dbt clean
```

### Generate documentation
```bash
dbt docs generate
dbt docs serve
```

---

## 📝 Naming Conventions

| Type | Pattern | Example | Location |
|------|---------|---------|----------|
| Staging Models | `stg_camara__<bundle>_<name>` | `stg_camara__partidos_ids` | `models/camara/partidos/staging/` |
| Intermediate | `int_camara__<subject>_<entity>` | `int_camara__votacoes_votos` | `models/camara/votacoes/intermediate/` |
| Marts | `fact_<events>` / `dim_<entities>` (plural) | `fact_votos`, `dim_deputados` | `models/camara/votacoes/marts/` |
| Tests | Descriptive snake_case | `test_id_nunca_null` | `tests/` |
| Seeds | `seed_<name>` | `seed_municipios.csv` | `seeds/` |

The rules for each layer are in `.claude/rules/`.

**Subjects:**
- `models/camara/blocos/` - Parliamentary blocs
- `models/camara/deputados/` - Deputy data
- `models/camara/despesas/` - Parliamentary quota expenses
- `models/camara/eventos/` - Parliamentary events
- `models/camara/frentes/` - Parliamentary fronts
- `models/camara/grupos/` - Parliamentary groups
- `models/camara/legislaturas/` - Legislatures
- `models/camara/orgaos/` - Parliamentary bodies
- `models/camara/partidos/` - Political parties
- `models/camara/proposicoes/` - Legislative propositions
- `models/camara/votacoes/` - Parliamentary votes

---

## 🗄️ Database/Schema Configuration

Each layer is written to its own database, set in `dbt_project.yml` (never with `config()` in a model):

| Layer | Database on `dev` and `prod` | Database on `ci` |
|-------|------------------------------|------------------|
| staging and seeds | `dataplatform-camara-<env>-db-staging` | `dataplatform-camara-dev-db-ci-pr-<number>` |
| intermediate | `dataplatform-camara-<env>-db-intermediate` | same as above |
| marts | `dataplatform-camara-<env>-db-marts` | same as above |

`macros/generate_schema_name.sql` replaces the `-staging` suffix of the target schema with the layer.

---

## ⚠️ Important Notes

1. **ANSI mode disabled**: Athena has limited ANSI SQL support - it is already disabled in `profiles.yml`
2. **Costs**: Athena charges per byte scanned - optimize your queries
3. **S3 Staging Dir**: make sure the `s3://<bucket>/athena-results/` folder exists
4. **Credentials**: never commit `profiles.yml` or `.env` - they are already in `.gitignore`

---

## 📚 Reference Documentation

- [dbt Documentation](https://docs.getdbt.com)
- [dbt Athena Adapter](https://github.com/dbt-labs/dbt-athena)
- [AWS Athena Docs](https://docs.aws.amazon.com/athena/)
- [AWS Glue Catalog](https://docs.aws.amazon.com/glue/latest/dg/catalog-and-crawler.html)

---

## 🤝 Next Steps

1. Create the `stg_*` models for the remaining subjects (one PR per subject)
2. Build the intermediate and marts models of the dimensional model

---

**Last updated**: 2026-12-28
