with
    source as (
        select *
        from {{ source('deputados', 'deputados__discursos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    deputado_id
                    , datahorainicio
                    , tipodiscurso
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_discursos as (
        select
            try(cast(from_iso8601_timestamp(datahorainicio) as timestamp)) as data_hora_inicio
            , try(cast(from_iso8601_timestamp(datahorafim) as timestamp)) as data_hora_fim
            , cast(faseevento as varchar) as fase_evento
            , cast(keywords as varchar) as keywords
            , cast(sumario as varchar) as sumario
            , cast(tipodiscurso as varchar) as tipo_discurso
            , cast(transcricao as varchar) as transcricao
            , cast(urievento as varchar) as uri_evento
            , cast(urlaudio as varchar) as url_audio
            , cast(urltexto as varchar) as url_texto
            , cast(urlvideo as varchar) as url_video
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_discursos
