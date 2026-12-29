with
    int_camara__orgaos_orgaos as (
        select *
        from {{ ref("int_camara__orgaos_orgaos") }}
    )

    , dim_orgaos as (
        select
            sk_orgao
            , id_orgao
            , sigla
            , nome
            , tipo_orgao
            , comissao_mp
            , ingestion_date
        from int_camara__orgaos_orgaos
    )

select *
from dim_orgaos
