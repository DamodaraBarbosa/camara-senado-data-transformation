with
    int_camara__votacoes_votos as (
        select *
        from {{ ref("int_camara__votacoes_votos") }}
    )

    , fact_votos as (
        select
            sk_voto
            , sk_votacao
            , id_votacao
            , sk_data
            , data
            , sk_deputado
            , id_deputado
            , sk_partido
            , id_partido
            , sigla_partido
            , sk_uf
            , sigla_uf
            , voto
            , orientacao_partido
            , orientacao_governo
            , seguiu_partido
            , seguiu_governo
            , ingestion_date
        from int_camara__votacoes_votos
    )

select *
from fact_votos
