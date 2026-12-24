with
    source as (
        select *
        from {{ source('orgaos', 'orgaos__membros') }}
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
                    , idorgao
                    , titulo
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

    , stg_camara__orgaos_membros as (
        select
            cast(id as bigint) as id_deputado
            , cast(uri as varchar) as uri
            , cast(nome as varchar) as nome
            , cast(siglapartido as varchar) as sigla_partido
            , cast(siglauf as varchar) as sigla_uf
            , cast(titulo as varchar) as titulo
            , try(cast(datainicio as date)) as data_inicio
            , try(cast(datafim as date)) as data_fim
            , cast(idorgao as bigint) as id_orgao
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(uriorgao as varchar) as uri_orgao
            , cast(siglaorgao as varchar) as sigla_orgao
            , cast(nomeorgao as varchar) as nome_orgao
            , cast(nomepublicacaoorgao as varchar) as nome_publicacao_orgao
            , try_cast(codtitulo as bigint) as cod_titulo
            , cast(uripartido as varchar) as uri_partido
            , cast(urlfoto as varchar) as url_foto
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__orgaos_membros
