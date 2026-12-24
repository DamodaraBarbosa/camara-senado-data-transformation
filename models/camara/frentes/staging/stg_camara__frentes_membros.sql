with
    source as (
        select *
        from {{ source('frentes', 'frentes__membros') }}
        {{ raw_sample_filter() }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    Some records come without id: in those cases the name is part of the key
    */
    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idfrente
                    , codtitulo
                    , case when id is null then nome end
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__frentes_membros as (
        select
            cast(id as bigint) as id_deputado
            , cast(uri as varchar) as uri
            , cast(nome as varchar) as nome
            , cast(siglapartido as varchar) as sigla_partido
            , cast(uripartido as varchar) as uri_partido
            , cast(siglauf as varchar) as sigla_uf
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(urlfoto as varchar) as url_foto
            , try_cast(codtitulo as bigint) as cod_titulo
            , cast(titulo as varchar) as titulo
            , try(cast(datainicio as date)) as data_inicio
            , try(cast(datafim as date)) as data_fim
            , cast(idfrente as bigint) as id_frente
            , cast(titulofrente as varchar) as titulo_frente
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__frentes_membros
