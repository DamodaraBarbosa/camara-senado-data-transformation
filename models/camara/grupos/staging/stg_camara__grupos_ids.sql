with
    source as (
        select *
        from {{ source('grupos', 'grupos__ids') }}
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

    , stg_camara__grupos_ids as (
        select
            cast(id as bigint) as id_grupo
            , cast(uri as varchar) as uri
            , cast(nome as varchar) as nome
            , try_cast(anocriacao as bigint) as ano_criacao
            , cast(resolucaotitulo as varchar) as resolucao_titulo
            , cast(resolucaouri as varchar) as resolucao_uri
            , cast(subvencionado as varchar) as subvencionado
            , cast(grupomisto as varchar) as grupo_misto
            , cast(ativo as varchar) as ativo
            , cast(observacoes as varchar) as observacoes
            , cast(ultimostatus as varchar) as ultimo_status
            , cast(projetotitulo as varchar) as projeto_titulo
            , cast(projetouri as varchar) as projeto_uri
            , try_cast(ultimostatusid.idlegislatura as bigint) as id_legislatura_ultimo_status
            , try(cast(from_iso8601_timestamp(ultimostatusid.datastatus) as date)) as ultimo_status_data_status
            , cast(ultimostatusid.presidentenome as varchar) as ultimo_status_presidente_nome
            , cast(ultimostatusid.presidenteuri as varchar) as ultimo_status_presidente_uri
            , cast(ultimostatusid.oficiotitulo as varchar) as ultimo_status_oficio_titulo
            , cast(ultimostatusid.oficiouri as varchar) as ultimo_status_oficio_uri
            , cast(ultimostatusid.documento as varchar) as ultimo_status_documento
            , cast(ultimostatusid.oficioautortipo as varchar) as ultimo_status_oficio_autor_tipo
            , cast(ultimostatusid.oficioautornome as varchar) as ultimo_status_oficio_autor_nome
            , cast(ultimostatusid.oficioautoruri as varchar) as ultimo_status_oficio_autor_uri
            , try(cast(from_iso8601_timestamp(ultimostatusid.oficiodataapresentacao) as date)) as ultimo_status_oficio_data_apresentacao
            , try(cast(from_iso8601_timestamp(ultimostatusid.oficiodatapublicacao) as date)) as ultimo_status_oficio_data_publicacao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__grupos_ids
