with
    int_camara__grupos_membros as (
        select *
        from {{ ref("int_camara__grupos_membros") }}
    )

    , fact_membros_grupos as (
        select
            sk_membro_grupo
            , sk_deputado
            , id_deputado
            , sk_grupo
            , id_grupo
            , sk_legislatura
            , id_legislatura
            , sk_cargo
            , titulo
            , sk_partido
            , id_partido
            , sigla_partido
            , sk_data_inicio
            , data_inicio
            , sk_data_fim
            , data_fim
            , ingestion_date
        from int_camara__grupos_membros
    )

select *
from fact_membros_grupos
