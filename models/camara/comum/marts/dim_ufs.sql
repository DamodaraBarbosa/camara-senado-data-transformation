with
    int_camara__comum_ufs as (
        select *
        from {{ ref("int_camara__comum_ufs") }}
    )

    , dim_ufs as (
        select
            sk_uf
            , sigla_uf
            , regiao
            , ingestion_date
        from int_camara__comum_ufs
    )

select *
from dim_ufs
