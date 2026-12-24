with
    source as (
        select *
        from {{ source('deputados', 'deputados__orgaos') }}
        {{ raw_sample_filter() }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    The same key may come with different end dates: prefer the open record and then the latest end date
    */
    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    deputado_id
                    , idorgao
                    , codtitulo
                    , datainicio
                order by
                    ingestion_date desc
                    , datafim desc nulls first
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_orgaos as (
        select
            cast(idorgao as bigint) as id_orgao
            , cast(uriorgao as varchar) as uri_orgao
            , cast(siglaorgao as varchar) as sigla_orgao
            , cast(nomeorgao as varchar) as nome_orgao
            , cast(nomepublicacao as varchar) as nome_publicacao
            , cast(titulo as varchar) as titulo
            , try_cast(codtitulo as bigint) as cod_titulo
            , try(cast(from_iso8601_timestamp(datainicio) as date)) as data_inicio
            , try(cast(from_iso8601_timestamp(datafim) as date)) as data_fim
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_orgaos
