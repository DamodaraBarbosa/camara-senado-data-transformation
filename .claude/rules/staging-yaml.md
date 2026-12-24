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
    description: "Staging model for the members of the parties (raw partidos__membros), deduplicated by id_deputado and id_partido (keeps the record with the latest ingestion_date)."
    data_tests:
      - unique_combination:
          columns:
            - "id_deputado"
            - "id_partido"
    columns:
      - name: id_deputado
        description: "Member identifier."
        data_tests:
          - not_null

      - name: ingestion_date
        description: "Date the record was ingested into the raw layer."
```

- Descriptions are written in English, quoted, on every column. The model description starts with "Staging model" and names the raw table and the dedup key.
- Columns are the same as in the SQL, in the same order, with a blank line between them.
- The description matches the type: "Date and time" only for `timestamp`, "Date" for `date`.

## Tests
- Key columns: `not_null`, unless raw delivers the key empty (explain it in the description).
- Single-column key: `unique` on the column.
- Composite key: `unique_combination` on the model. If the project lacks this generic test, create it in `tests/generic/`.
- Model with no stable key: no uniqueness test, with the reason in the description.

## Source YAML
One per subject (`<subject>.yml`), with `name`, `schema` and `tables`. Each table has a `description`; each column has `name` and `data_type`, both quoted.

## DO and DON'T

### One model per file
```yaml
# DO: stg_camara__blocos_ids.yml
models:
  - name: stg_camara__blocos_ids

# DON'T: blocos_models.yml
models:
  - name: stg_camara__blocos_ids
  - name: stg_camara__blocos_partidos
```

### Columns match the SQL
The SQL returns `id_bloco`, `nome`, `ingestion_date`:

```yaml
# DO: same names, same order
columns:
  - name: id_bloco
  - name: nome
  - name: ingestion_date

# DON'T: old name, different order, missing column
columns:
  - name: nome
  - name: id
```

### Descriptions
```yaml
# DO
- name: id_deputado
  description: "Deputy identifier, to join with stg_camara__deputados_ids."
- name: data_inicio   # date
  description: "Start date in the body."

# DON'T
- name: id_deputado
  description: deputy id      # unquoted and says nothing new
- name: data_inicio   # date
  description: "Date and time the deputy started in the body."   # the type has no time
```

### Uniqueness tests
Key of `partidos_membros`: `id_deputado` + `id_partido`.

```yaml
# DO: test the combination on the model
data_tests:
  - unique_combination:
      columns:
        - "id_deputado"
        - "id_partido"

# DON'T: a deputy may appear in more than one party, so this fails on valid data
- name: id_deputado
  data_tests:
    - unique
```

### Failing tests
```yaml
# DON'T: silence the test so the build passes
- name: id_bloco
  data_tests:
    - unique:
        config:
          severity: warn
```

**DO** find the duplicated rows, fix the dedup key, or ask the user before changing the test.

### End of file
- **DO** end with exactly one newline.
- **DON'T** leave an extra blank line.
