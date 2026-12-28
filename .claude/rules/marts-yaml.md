---
paths:
  - "models/**/marts/**/*.yml"
  - "models/**/marts/**/*.yaml"
---

# YAML standard for marts models (dbt)

The file ends with a single newline.

## Model YAML
- One file per model, with the same name as the `.sql`.
- Descriptions are in English, quoted, on the model and on every column.
- The model description starts with "Dimension" or "Fact" and states the intermediate model it reads and the grain.
- Columns are the same as in the SQL, in the same order, with a blank line between them.
- A column keeps the description it has in the intermediate model.

## Required tests
| Column | Tests |
|---|---|
| Own `sk_` | `unique`, `not_null` |
| Natural key, single column | `unique`, `not_null` |
| Natural key, composite | `unique_combination` on the model, `not_null` on each part |
| `sk_` pointing to a dimension | `relationships` to the `dim_` model |
| Categorical column (`status_situacao`) | `accepted_values` |

- Same exceptions as in `intermediate-yaml.md`.

```yaml
version: 2

models:
  - name: fact_votos
    description: "Fact of the votes, built from int_camara__votacoes_votos, one row per deputy and voting."
    columns:
      - name: sk_deputado
        description: "Surrogate key of the deputy. Null when the deputy is not found."
        data_tests:
          - relationships:
              to: ref('dim_deputados')
              field: sk_deputado
```
