---
paths:
  - "models/**/intermediate/**/*.yml"
  - "models/**/intermediate/**/*.yaml"
---

# YAML standard for intermediate models (dbt)

The file ends with a single newline.

## Model YAML
- One file per model, with the same name as the `.sql`.
- Descriptions are in English, quoted, on the model and on every column.
- The model description starts with "Intermediate model" and states the source models, the business rules applied and the grain.
- Columns are the same as in the SQL, in the same order, with a blank line between them.

## Required tests
| Column | Tests |
|---|---|
| Own `sk_` | `unique`, `not_null` |
| Natural key, single column | `unique`, `not_null` |
| Natural key, composite | `unique_combination` on the model, `not_null` on each part |
| `sk_` pointing to a dimension | `relationships` to the dimension's intermediate model |
| Categorical column (`status_situacao`) | `accepted_values` |

- `not_null` may be left out when the source delivers the key empty: explain it in the description.
- Take `accepted_values` from the data, not from guesses.
- A failing test is not silenced with `severity: warn`: find the cause or ask the user.

```yaml
version: 2

models:
  - name: int_camara__votacoes_votos
    description: "Intermediate model for the votes (stg_camara__votacoes_votos), one row per deputy and voting."
    columns:
      - name: sk_deputado
        description: "Surrogate key of the deputy. Null when the deputy is not found."
        data_tests:
          - relationships:
              to: ref('int_camara__deputados_deputados')
              field: sk_deputado
```
