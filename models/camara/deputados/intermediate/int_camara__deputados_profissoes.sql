with
    stg_camara__deputados_profissoes as (
        select *
        from {{ ref("stg_camara__deputados_profissoes") }}
    )

    , stg_camara__deputados_ocupacoes as (
        select *
        from {{ ref("stg_camara__deputados_ocupacoes") }}
    )

    , titles as (
        select
            id_deputado
            , trim(titulo) as titulo
            , 'Profissão' as tipo
            , ingestion_date
        from stg_camara__deputados_profissoes

        union all

        select
            id_deputado
            , trim(titulo) as titulo
            , 'Ocupação' as tipo
            , ingestion_date
        from stg_camara__deputados_ocupacoes
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    The titles are free text and the same one comes with different capitalization
    */
    , grouped as (
        select
            min(titulo) as titulo
            , tipo
            , max(ingestion_date) as ingestion_date
        from titles
        where titulo <> ''
        group by
            lower(titulo)
            , tipo
    )

    , int_camara__deputados_profissoes as (
        select
            {{ dbt_utils.generate_surrogate_key(["lower(titulo)", "tipo"]) }} as sk_profissao
            , cast(titulo as varchar) as titulo
            , cast(tipo as varchar) as tipo
            , ingestion_date
        from grouped
    )

select *
from int_camara__deputados_profissoes
