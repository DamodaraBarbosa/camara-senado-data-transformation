---
paths:
  - "models/**/staging/**/*.yml"
  - "models/**/staging/**/*.yaml"
---

# YAML standard for staging models (dbt)

The file ends with a single newline.

## Model YAML
One file per model, with the same name as the `.sql`.

```yaml
version: 2

models:
  - name: stg_camara__partidos_membros
    description: "Staging dos parlamentares membros dos partidos (raw partidos__membros), deduplicado por id_deputado e id_partido (mantém o registro com ingestion_date mais recente)."
    data_tests:
      - unique_combination:
          columns:
            - "id_deputado"
            - "id_partido"
    columns:
      - name: id_deputado
        description: "Identificador do parlamentar."
        data_tests:
          - not_null

      - name: ingestion_date
        description: "Data de ingestão do registro na camada raw."
```

- Descriptions are written in Portuguese, quoted, on every column. The model description starts with "Staging" and names the raw table and the dedup key.
- Columns are the same as in the SQL, in the same order, with a blank line between them.
- The description matches the type: "Data e hora" only for `timestamp`, "Data" for `date`.

## Tests
- Key columns: `not_null`, unless raw delivers the key empty (explain it in the description).
- Single-column key: `unique` on the column.
- Composite key: `unique_combination` on the model. If the project lacks this generic test, create it in `tests/generic/`.
- Model with no stable key: no uniqueness test, with the reason in the description.

## Source YAML
One per subject (`<subject>.yml`), with `name`, `schema` and `tables`. Each table has a `description`; each column has `name` and `data_type`, both quoted.

## DO and DON'T

**DO**
- Keep one YAML per model, with columns in the same order as the SQL.
- Describe every model and column in Portuguese, between quotes.
- Test composite keys with `unique_combination` and single keys with `unique`.
- Update descriptions when a column is renamed or changes type.

**DON'T**
- Don't group several models in one YAML.
- Don't list a column that the SQL doesn't return, or omit one it does.
- Don't write "Data e hora" for a `date` column.
- Don't drop or weaken a failing test to make the build pass.
- Don't leave a blank line at the end of the file (end it with a single newline).
