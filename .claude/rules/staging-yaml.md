---
paths:
  - "models/**/staging/**/*.yml"
  - "models/**/staging/**/*.yaml"
---

# Padrão de YAML para modelos staging (dbt)

O arquivo termina com uma única quebra de linha.

## YAML de modelo
Um arquivo por modelo, com o mesmo nome do `.sql`.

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

- Descrições em português, entre aspas, em todas as colunas. A do modelo começa com "Staging", cita a tabela raw e a chave de dedup.
- As colunas são as mesmas do SQL, na mesma ordem, com uma linha em branco entre elas.
- A descrição acompanha o tipo: "Data e hora" só para `timestamp`, "Data" para `date`.

## Testes
- Colunas da chave: `not_null`, exceto quando a raw traz a chave vazia (explique na descrição).
- Chave simples: `unique` na coluna.
- Chave composta: `unique_combination` no modelo. Se o projeto não tiver esse teste genérico, crie-o em `tests/generic/`.
- Modelo sem chave estável: sem teste de unicidade, com o motivo na descrição.

## YAML de sources
Um por assunto (`<assunto>.yml`), com `name`, `schema` e `tables`. Cada tabela tem `description`; cada coluna, `name` e `data_type` entre aspas.
