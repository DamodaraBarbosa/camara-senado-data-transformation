with
    source as (
        select *
        from {{ source('eventos', 'eventos__ids') }}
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

    , stg_camara__eventos_ids as (
        select
            cast(urideputados as varchar) as uri_deputados
            , cast(uriconvidados as varchar) as uri_convidados
            , cast(fases as varchar) as fases
            , cast(id as bigint) as id_evento
            , cast(uri as varchar) as uri
            , try(cast(from_iso8601_timestamp(datahorainicio) as timestamp)) as data_hora_inicio
            , try(cast(from_iso8601_timestamp(datahorafim) as timestamp)) as data_hora_fim
            , cast(situacao as varchar) as situacao
            , cast(descricaotipo as varchar) as descricao_tipo
            , cast(descricao as varchar) as descricao
            , cast(localexterno as varchar) as local_externo
            , cast(orgaos as varchar) as orgaos
            , cast(requerimentos as varchar) as requerimentos
            , cast(localcamara.nome as varchar) as local_camara_nome
            , cast(localcamara.predio as varchar) as local_camara_predio
            , cast(localcamara.sala as varchar) as local_camara_sala
            , cast(localcamara.andar as varchar) as local_camara_andar
            , cast(urldocumentopauta as varchar) as url_documento_pauta
            , cast(urlregistro as varchar) as url_registro
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__eventos_ids
