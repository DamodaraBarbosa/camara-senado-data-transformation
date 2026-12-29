with
    int_camara__votacoes_votacoes as (
        select *
        from {{ ref("int_camara__votacoes_votacoes") }}
    )

    , fact_votacoes as (
        select
            sk_votacao
            , id_votacao
            , sk_data
            , data
            , sk_orgao
            , id_orgao
            , sk_proposicao
            , id_proposicao
            , sk_legislatura
            , id_legislatura
            , plenario
            , nominal
            , aprovada
            , votos_sim
            , votos_nao
            , votos_outros
            , orientacao_governo
            , governo_venceu
            , ingestion_date
        from int_camara__votacoes_votacoes
    )

select *
from fact_votacoes
