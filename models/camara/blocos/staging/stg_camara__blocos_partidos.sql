with
    source as (
        select *
        from {{ source('blocos', 'blocos__partidos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idbloco
                    , sigla
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__blocos_partidos as (
        select
            cast(id as bigint) as id_federacao_ou_bloco
            , cast(sigla as varchar) as sigla
            , cast(nome as varchar) as nome
            , cast(uri as varchar) as uri
            , cast(idbloco as varchar) as id_bloco
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__blocos_partidos
