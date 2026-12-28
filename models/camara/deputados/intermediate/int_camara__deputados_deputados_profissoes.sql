with
    stg_camara__deputados_profissoes as (
        select *
        from {{ ref("stg_camara__deputados_profissoes") }}
    )

    , stg_camara__deputados_ocupacoes as (
        select *
        from {{ ref("stg_camara__deputados_ocupacoes") }}
    )

    , int_camara__deputados_deputados as (
        select *
        from {{ ref("int_camara__deputados_deputados") }}
    )

    , int_camara__deputados_profissoes as (
        select *
        from {{ ref("int_camara__deputados_profissoes") }}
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
    A deputy repeats an occupation when it was held in more than one place or period
    */
    , links as (
        select
            id_deputado
            , lower(titulo) as titulo_key
            , tipo
            , max(ingestion_date) as ingestion_date
        from titles
        where titulo <> ''
        group by
            id_deputado
            , lower(titulo)
            , tipo
    )

    , int_camara__deputados_deputados_profissoes as (
        select
            {{ dbt_utils.generate_surrogate_key(["links.id_deputado", "links.titulo_key", "links.tipo"]) }} as sk_deputado_profissao
            , deputados.sk_deputado
            , links.id_deputado
            , profissoes.sk_profissao
            , profissoes.titulo
            , profissoes.tipo
            , links.ingestion_date
        from links
        left join int_camara__deputados_deputados as deputados
            on links.id_deputado = deputados.id_deputado
        left join int_camara__deputados_profissoes as profissoes
            on links.titulo_key = lower(profissoes.titulo)
            and links.tipo = profissoes.tipo
    )

select *
from int_camara__deputados_deputados_profissoes
