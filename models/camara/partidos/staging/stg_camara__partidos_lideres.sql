with
    source as (
        select *
        from {{ source('partidos', 'partidos__lideres') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idpartido
                    , codtitulo
                    , datainicio
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__partidos_lideres as (
        select
            cast(id as bigint) as id_deputado
            , cast(uri as varchar) as uri
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(nome as varchar) as nome
            , cast(siglapartido as varchar) as sigla_partido
            , cast(uripartido as varchar) as uri_partido
            , cast(siglauf as varchar) as sigla_uf
            , cast(email as varchar) as email
            , cast(urlfoto as varchar) as url_foto
            , cast(titulo as varchar) as titulo
            , cast(codtitulo as bigint) as cod_titulo
            , try(cast(datainicio as date)) as data_inicio
            , try(cast(datafim as date)) as data_fim
            , cast(idpartido as bigint) as id_partido
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__partidos_lideres
