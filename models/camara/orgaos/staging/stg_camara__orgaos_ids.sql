with
    source as (
        select *
        from {{ source('orgaos', 'orgaos__ids') }}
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

    , stg_camara__orgaos_ids as (
        select
            cast(id as bigint) as id_orgao
            , cast(uri as varchar) as uri
            , cast(sigla as varchar) as sigla
            , cast(nome as varchar) as nome
            , cast(apelido as varchar) as apelido
            , cast(codtipoorgao as bigint) as cod_tipo_orgao
            , cast(tipoorgao as varchar) as tipo_orgao
            , cast(nomepublicacao as varchar) as nome_publicacao
            , cast(nomeresumido as varchar) as nome_resumido
            , try(cast(from_iso8601_timestamp(datainicio) as date)) as data_inicio
            , try(cast(from_iso8601_timestamp(datainstalacao) as date)) as data_instalacao
            , try(cast(from_iso8601_timestamp(datafim) as date)) as data_fim
            , try(cast(from_iso8601_timestamp(datafimoriginal) as date)) as data_fim_original
            , cast(casa as varchar) as casa
            , cast(sala as varchar) as sala
            , cast(urlwebsite as varchar) as url_website
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__orgaos_ids
