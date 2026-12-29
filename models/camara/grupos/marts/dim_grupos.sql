with
    int_camara__grupos_grupos as (
        select *
        from {{ ref("int_camara__grupos_grupos") }}
    )

    , dim_grupos as (
        select
            sk_grupo
            , id_grupo
            , nome
            , pais_bloco
            , regiao
            , tipo
            , decada_criacao
            , ativo
            , ingestion_date
        from int_camara__grupos_grupos
    )

select *
from dim_grupos
