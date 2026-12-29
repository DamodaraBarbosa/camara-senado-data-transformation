with
    int_camara__orgaos_membros as (
        select *
        from {{ ref("int_camara__orgaos_membros") }}
    )

    , fact_membros_orgaos as (
        select
            sk_membro_orgao
            , sk_deputado
            , id_deputado
            , sk_orgao
            , id_orgao
            , sk_cargo
            , titulo
            , sk_partido
            , id_partido
            , sigla_partido
            , sk_data_inicio
            , data_inicio
            , sk_data_fim
            , data_fim
            , vigente
            , ingestion_date
        from int_camara__orgaos_membros
    )

select *
from fact_membros_orgaos
