with
    int_camara__proposicoes_apresentacoes as (
        select *
        from {{ ref("int_camara__proposicoes_apresentacoes") }}
    )

    , fact_proposicoes as (
        select
            sk_proposicao
            , id_proposicao
            , sk_data
            , data_apresentacao
            , sk_orgao
            , id_orgao
            , sk_legislatura
            , id_legislatura
            , qtd
            , ingestion_date
        from int_camara__proposicoes_apresentacoes
    )

select *
from fact_proposicoes
