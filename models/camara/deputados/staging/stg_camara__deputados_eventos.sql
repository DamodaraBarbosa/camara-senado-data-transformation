with
    source as (
        select *
        from {{ source('deputados', 'deputados__eventos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , deputado_id
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_eventos as (
        select
            cast(id as bigint) as id_evento
            , cast(uri as varchar) as uri
            , try(cast(from_iso8601_timestamp(datahorainicio) as timestamp)) as data_hora_inicio
            , try(cast(from_iso8601_timestamp(datahorafim) as timestamp)) as data_hora_fim
            , cast(situacao as varchar) as situacao
            , cast(descricaotipo as varchar) as descricao_tipo
            , cast(descricao as varchar) as descricao
            , cast(localexterno as varchar) as local_externo
            , cast(orgaos as varchar) as orgaos
            , cast(localcamara as varchar) as local_camara
            , cast(urlregistro as varchar) as url_registro
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_eventos
