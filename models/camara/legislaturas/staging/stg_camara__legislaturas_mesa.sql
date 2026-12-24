with
    source as (
        select *
        from {{ source('legislaturas', 'legislaturas__mesa') }}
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
                    id
                    , idlegislatura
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

    , stg_camara__legislaturas_mesa as (
        select
            cast(id as bigint) as id_deputado
            , cast(uri as varchar) as uri
            , cast(nome as varchar) as nome
            , cast(siglapartido as varchar) as sigla_partido
            , cast(uripartido as varchar) as uri_partido
            , cast(siglauf as varchar) as sigla_uf
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(urlfoto as varchar) as url_foto
            , cast(email as varchar) as email
            , try(cast(datainicio as date)) as data_inicio
            , try(cast(datafim as date)) as data_fim
            , cast(titulo as varchar) as titulo
            , try_cast(codtitulo as bigint) as cod_titulo
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__legislaturas_mesa
