with
    source as (
        select *
        from {{ source('deputados', 'deputados__profissoes') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    deputado_id
                    , codtipoprofissao
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_profissoes as (
        select
            try(cast(from_iso8601_timestamp(datahora) as timestamp)) as data_hora
            , cast(codtipoprofissao as bigint) as cod_tipo_profissao
            , cast(titulo as varchar) as titulo
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_profissoes
