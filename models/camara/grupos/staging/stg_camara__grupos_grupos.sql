with
    source as (
        select *
        from {{ source('grupos', 'grupos__grupos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idlegislatura
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__grupos_grupos as (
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
            , try_cast(ultimostatus.idlegislatura as bigint) as id_legislatura_ultimo_status
            , try(cast(from_iso8601_timestamp(ultimostatus.datastatus) as date)) as ultimo_status_data_status
            , cast(ultimostatus.presidentenome as varchar) as ultimo_status_presidente_nome
            , cast(ultimostatus.presidenteuri as varchar) as ultimo_status_presidente_uri
            , cast(ultimostatus.oficiotitulo as varchar) as ultimo_status_oficio_titulo
            , cast(ultimostatus.oficiouri as varchar) as ultimo_status_oficio_uri
            , cast(idlegislatura as bigint) as id_legislatura
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__grupos_grupos
