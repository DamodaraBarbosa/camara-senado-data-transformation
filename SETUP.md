# Setup and Troubleshooting - dbt + Athena

## Step by step

```bash
source .venv/bin/activate
pip install -r requirements.txt
cp profiles.yml.example profiles.yml   # first time only
source .env                            # see ATHENA_CONFIG.md
aws sts get-caller-identity            # validates the AWS credentials
dbt debug                              # expected: All checks passed!
```

## Common errors

### "Profile not found"
`profiles.yml` is neither in the project nor in `~/.dbt/`.
```bash
dbt debug --profiles-dir .
```

### "Cannot connect to Athena" / credentials
```bash
aws configure
aws s3 ls s3://dataplatform-camara-dev-db/
```

### "S3 staging directory not found"
```bash
aws s3api put-object --bucket dataplatform-camara-dev-db --key athena-results/
```

### "Table not found" on a raw source
The table has not been created in Glue yet:
```bash
dbt run-operation create_raw_tables --target prod --args '{select: votacoes__votacoes}'
```

### "Source without columns" / "has no data_type"
Every table in `models/camara/<subject>/staging/<subject>.yml` needs `columns` with `data_type`. Generate a draft with `python scripts/infer_columns.py sample.json`.

### Freshness test failing
`assert_raw_votacoes_fresh` fails if the latest partition is older than 8 days. On dev this is expected when there is no recent ingestion.

## Final validation

```bash
dbt debug
dbt ls
dbt build --select stg_camara__votacoes_votacoes
```

## Model structure

`models/camara/<subject>/{staging,intermediate,marts}/`, with the 11 subjects: blocos, deputados, despesas, eventos, frentes, grupos, legislaturas, orgaos, partidos, proposicoes, votacoes. All materialized as `table`.

```bash
dbt run --select tag:votacoes
dbt test --select tag:votacoes
```
