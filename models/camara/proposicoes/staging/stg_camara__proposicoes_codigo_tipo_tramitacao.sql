with
    source as (
        select *
        from {{ source('proposicoes', 'proposicoes__codigo_tipo_tramitacao') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by cod
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__proposicoes_codigo_tipo_tramitacao as (
        select
            cast(cod as varchar) as cod
            , cast(sigla as varchar) as sigla
            , cast(nome as varchar) as nome
            , cast(descricao as varchar) as descricao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__proposicoes_codigo_tipo_tramitacao
