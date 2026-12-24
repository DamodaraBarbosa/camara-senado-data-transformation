with
    source as (
        select *
        from {{ source('deputados', 'deputados__ocupacoes') }}
        {{ raw_sample_filter() }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    There is no occupation identifier: keep only the latest list of each deputy, so corrected versions are not retained
    */
    , ranked_snapshot as (
        select
            *
            , rank() over (
                partition by deputado_id
                order by ingestion_date desc
            ) as snapshot_rank
        from source
    )

    , latest_snapshot as (
        select *
        from ranked_snapshot
        where snapshot_rank = 1
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    deputado_id
                    , titulo
                    , entidade
                    , entidadeuf
                    , entidadepais
                    , anoinicio
                    , anofim
                order by ingestion_date desc
            ) as row_num
        from latest_snapshot
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_ocupacoes as (
        select
            cast(titulo as varchar) as titulo
            , cast(entidade as varchar) as entidade
            , cast(entidadeuf as varchar) as entidade_uf
            , cast(entidadepais as varchar) as entidade_pais
            , cast(anoinicio as bigint) as ano_inicio
            , cast(anofim as bigint) as ano_fim
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_ocupacoes
