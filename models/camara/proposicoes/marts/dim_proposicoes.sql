with
    int_camara__proposicoes_proposicoes as (
        select *
        from {{ ref("int_camara__proposicoes_proposicoes") }}
    )

    , dim_proposicoes as (
        select
            sk_proposicao
            , id_proposicao
            , sigla_tipo
            , descricao_tipo
            , numero
            , ano
            , ementa
            , situacao_atual
            , regime_tramitacao
            , virou_lei
            , sem_relator
            , ingestion_date
        from int_camara__proposicoes_proposicoes
    )

select *
from dim_proposicoes
