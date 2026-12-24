with
    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    One file from 2026-08-30 nests the whole record inside id, which breaks reading the column as
    bigint. For that reason id (equal to idgrupo) is not read and rows without idgrupo are dropped
    */
    source as (
        select
            nome
            , membros
            , idgrupo
            , ingestion_date
        from {{ source('grupos', 'grupos__membros') }}
        where idgrupo is not null
            {{ raw_sample_filter('and') }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by idgrupo
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__grupos_membros as (
        select
            cast(nome as varchar) as nome
            , cast(membros as varchar) as membros
            , cast(idgrupo as bigint) as id_grupo
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__grupos_membros
