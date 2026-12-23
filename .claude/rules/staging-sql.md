---
paths:
  - "models/**/staging/**/*.sql"
---

# Padrão de SQL para modelos staging (dbt)

## Formatação
- Palavras-chave em minúsculas, indentação de 4 espaços, uma linha em branco entre CTEs.
- Um campo por linha, com a vírgula à esquerda. Vale para `select`, `partition by`, `order by` e `group by`.
- Cláusula com mais de um campo: a palavra-chave fica sozinha e todos os campos vão nas linhas de baixo. Com um campo só, fica em uma linha (`partition by id_orgao`).
- Argumentos de função não são quebrados (`coalesce(a, b)`, `json_extract_scalar(item, '$.cod')`).
- O arquivo termina com uma única quebra de linha.
- Sem `config()` no modelo: a materialização fica no `dbt_project.yml`.
- Comentários em português, acima da CTE, só para explicar o motivo de uma regra fora do comum.

## Estrutura
CTEs `source` → `ranked_source` → `dedup_source` → CTE com o nome do modelo, seguida de `select *`.

```sql
with
    source as (
        select *
        from {{ source('partidos', 'partidos__membros') }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idpartido
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__partidos_membros as (
        select
            cast(id as bigint) as id_deputado
            , cast(nome as varchar) as nome
            , cast(idpartido as bigint) as id_partido
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__partidos_membros
```

- A dedup mantém o registro com `ingestion_date` mais recente. CTEs extras (abrir JSON, escolher o último snapshot) entram antes de `ranked_source`.

## CTE final
- Toda coluna tem cast explícito, mesmo quando o tipo já está certo. `ingestion_date` é a última e não tem cast.
- A ordem das colunas segue a da source.
- Nomes em `snake_case`. Campos de struct são achatados com o prefixo do struct (`relator.nome` → `relator_nome`).

| Valor na raw | Na staging |
|---|---|
| string | `cast(x as varchar)` |
| bigint, double, boolean | `cast` para o mesmo tipo |
| string com número inteiro | `try_cast(x as bigint)` |
| string de data sem horário relevante | `try(cast(x as date))` |
| string de data e hora, destino `date` | `try(cast(from_iso8601_timestamp(x) as date))` |
| string de data e hora, destino `timestamp` | `try(cast(from_iso8601_timestamp(x) as timestamp))` |

## IDs
- Sempre `id_<entidade>`, inclusive a chave própria. Nunca `id` nem `<entidade>_id`.
- A entidade é a que o valor identifica, não o assunto do modelo: em `partidos_membros`, `id` é `id_deputado`.
- Em structs, o prefixo vai para o fim: `relator.id` → `id_relator`; `relator.idlegislatura` → `id_legislatura_relator`.
- Uma coluna só se chama `id_<entidade>` se guardar o identificador (um ano de início, por exemplo, não é).
- Códigos de tabelas de domínio continuam como `cod`.

## Datas
- `timestamp` para metadados de registro (quando algo foi registrado, aberto ou atualizado) e para horários que fazem parte da informação (início e fim de evento, apresentação de proposição). O nome contém `data_hora`.
- Todo o resto é `date`, com nome `data_*` (ou `<prefixo>_data_*`).
- Se a conversão para `date` descartar horários preenchidos, avise o usuário.
