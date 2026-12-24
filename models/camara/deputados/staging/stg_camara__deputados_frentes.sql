with
    source as (
        select *
        from {{ source('deputados', 'deputados__frentes') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , deputado_id
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_frentes as (
        select
            cast(id as bigint) as id_frente
            , cast(uri as varchar) as uri
            , cast(titulo as varchar) as titulo
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_frentes
