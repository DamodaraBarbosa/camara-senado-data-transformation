with
    source as (
        select *
        from {{ source('blocos', 'blocos__blocos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by id
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__blocos_blocos as (
        select
            cast(id as varchar) as id_bloco
            , cast(uri as varchar) as uri
            , cast(nome as varchar) as nome
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(federacao as boolean) as federacao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__blocos_blocos
