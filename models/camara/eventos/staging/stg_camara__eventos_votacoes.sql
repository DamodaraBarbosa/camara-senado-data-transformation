with
    source as (
        select *
        from {{ source('eventos', 'eventos__votacoes') }}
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

    , stg_camara__eventos_votacoes as (
        select
            cast(id as varchar) as id_votacao
            , cast(uri as varchar) as uri
            , try(cast(data as date)) as data
            , try(cast(from_iso8601_timestamp(datahoraregistro) as timestamp)) as data_hora_registro
            , cast(siglaorgao as varchar) as sigla_orgao
            , cast(uriorgao as varchar) as uri_orgao
            , cast(urievento as varchar) as uri_evento
            , cast(proposicaoobjeto as varchar) as proposicao_objeto
            , cast(uriproposicaoobjeto as varchar) as uri_proposicao_objeto
            , cast(descricao as varchar) as descricao
            , cast(aprovacao as bigint) as aprovacao
            , cast(idevento as bigint) as id_evento
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__eventos_votacoes
