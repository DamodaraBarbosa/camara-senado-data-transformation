with
    source as (
        select *
        from {{ source('proposicoes', 'proposicoes__proposicoes') }}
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

    , stg_camara__proposicoes_proposicoes as (
        select
            cast(id as bigint) as id_proposicao
            , cast(uri as varchar) as uri
            , cast(siglatipo as varchar) as sigla_tipo
            , cast(codtipo as bigint) as cod_tipo
            , cast(numero as bigint) as numero
            , cast(ano as bigint) as ano
            , cast(ementa as varchar) as ementa
            , try(cast(from_iso8601_timestamp(dataapresentacao) as timestamp)) as data_hora_apresentacao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__proposicoes_proposicoes
