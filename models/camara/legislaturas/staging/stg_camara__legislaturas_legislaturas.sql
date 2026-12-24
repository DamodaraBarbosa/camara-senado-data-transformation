with
    source as (
        select *
        from {{ source('legislaturas', 'legislaturas__legislaturas') }}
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

    , stg_camara__legislaturas_legislaturas as (
        select
            cast(id as bigint) as id_legislatura
            , cast(uri as varchar) as uri
            , try(cast(datainicio as date)) as data_inicio
            , try(cast(datafim as date)) as data_fim
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__legislaturas_legislaturas
