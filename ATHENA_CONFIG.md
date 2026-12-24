# Athena + dbt Configuration

## Infrastructure

- Region: `us-east-1`; workgroup: `primary`
- Buckets: `dataplatform-camara-{dev,prod}-db` (data in `raw/`, Athena results in `athena-results/`, dbt outputs in `dbt/`)
- Glue databases per environment: `dataplatform-camara-{dev,prod}-db-{raw,staging,intermediate,marts}`
- The equivalent `dataplatform-senado-*` ones also exist, still without raw data and currently out of the project scope.

## Local configuration

### `.env` (gitignored)

```bash
export DBT_DEFAULT_TARGET=dev
export DEV_BUCKET=dataplatform-camara-dev-db
export DEV_REGION=us-east-1
export DEV_WORKGROUP=dataplatform-dbt-dev
export PROD_BUCKET=dataplatform-camara-prod-db
export PROD_REGION=us-east-1
export PROD_WORKGROUP=primary
```

### `profiles.yml` (gitignored)

Copy it from `profiles.yml.example`. Each target uses `database: awsdatacatalog` and `schema: <BUCKET>-staging`; `s3_staging_dir` and `s3_data_dir` derive from the bucket.

### AWS authentication

`aws configure` (credentials in `~/.aws/credentials`) or the `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY` variables. In CI, one OIDC role per environment.

## Raw layer

The Glue tables of `raw/` are created by dbt (`dbt run-operation create_raw_tables`) from `models/camara/<subject>/staging/<subject>.yml`. See the "Glue catalog of the raw layer" section in `README.md`.

## Notes

1. Athena charges per byte scanned.
2. `create_raw_tables` runs a metadata `DROP`/`CREATE`: it only runs on the prod target.
3. Views do not accept `"$file_modified_time"` in Athena; use `table` for models that depend on it.
