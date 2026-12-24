with
    source as (
        select *
        from {{ source('votacoes', 'votacoes__orientacoes') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    votacao_id
                    , siglabancada
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__votacoes_orientacoes as (
        select
            cast(votacao_id as varchar) as id_votacao
            , cast(urivotacao as varchar) as uri_votacao
            , cast(siglaorgao as varchar) as sigla_orgao
            , cast(descricao as varchar) as descricao
            , cast(siglabancada as varchar) as sigla_bancada
            , cast(uribancada as varchar) as uri_bancada
            , cast(orientacao as varchar) as orientacao
            , cast(codtipolideranca as varchar) as cod_tipo_lideranca
            , cast(uripartido as varchar) as uri_partido
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__votacoes_orientacoes
