with
    seed_ufs as (
        select *
        from {{ ref("seed_ufs") }}
    )

    , stg_camara__deputados_deputados as (
        select *
        from {{ ref("stg_camara__deputados_deputados") }}
    )

    , deputados_ufs as (
        select
            sigla_uf
            , max(ingestion_date) as ingestion_date
        from stg_camara__deputados_deputados
        group by sigla_uf
    )

    , int_camara__comum_ufs as (
        select
            {{ dbt_utils.generate_surrogate_key(["seed_ufs.sigla_uf"]) }} as sk_uf
            , cast(seed_ufs.sigla_uf as varchar) as sigla_uf
            , cast(seed_ufs.regiao as varchar) as regiao
            , deputados_ufs.ingestion_date
        from seed_ufs
        left join deputados_ufs
            on seed_ufs.sigla_uf = deputados_ufs.sigla_uf
    )

select *
from int_camara__comum_ufs
