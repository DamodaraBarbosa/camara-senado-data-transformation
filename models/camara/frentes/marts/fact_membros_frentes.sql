with
    int_camara__frentes_membros as (
        select *
        from {{ ref("int_camara__frentes_membros") }}
    )

    , fact_membros_frentes as (
        select
            sk_membro_frente
            , sk_deputado
            , id_deputado
            , sk_frente
            , id_frente
            , sk_legislatura
            , id_legislatura
            , sk_cargo
            , titulo
            , sk_partido
            , id_partido
            , sigla_partido
            , nome_sem_id
            , ingestion_date
        from int_camara__frentes_membros
    )

select *
from fact_membros_frentes
