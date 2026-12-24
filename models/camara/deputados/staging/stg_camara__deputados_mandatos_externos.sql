with
    source as (
        select *
        from {{ source('deputados', 'deputados__mandatos_externos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    deputado_id
                    , cargo
                    , siglauf
                    , municipio
                    , anoinicio
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_mandatos_externos as (
        select
            try_cast(anoinicio as bigint) as ano_inicio
            , try_cast(anofim as bigint) as ano_fim
            , cast(cargo as varchar) as cargo
            , cast(siglauf as varchar) as sigla_uf
            , cast(municipio as varchar) as municipio
            , cast(siglapartidoeleicao as varchar) as sigla_partido_eleicao
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_mandatos_externos
