with
    stg_camara__legislaturas_mesa as (
        select *
        from {{ ref("stg_camara__legislaturas_mesa") }}
    )

    , stg_camara__legislaturas_lideres as (
        select *
        from {{ ref("stg_camara__legislaturas_lideres") }}
    )

    , stg_camara__deputados_orgaos as (
        select *
        from {{ ref("stg_camara__deputados_orgaos") }}
    )

    , stg_camara__orgaos_membros as (
        select *
        from {{ ref("stg_camara__orgaos_membros") }}
    )

    , stg_camara__frentes_membros as (
        select *
        from {{ ref("stg_camara__frentes_membros") }}
    )

    , stg_camara__grupos_membros as (
        select *
        from {{ ref("stg_camara__grupos_membros") }}
    )

    , titles as (
        select
            titulo
            , 'Mesa' as contexto
            , ingestion_date
        from stg_camara__legislaturas_mesa

        union all

        select
            titulo
            , 'Liderança' as contexto
            , ingestion_date
        from stg_camara__legislaturas_lideres

        union all

        select
            titulo
            , 'Órgão' as contexto
            , ingestion_date
        from stg_camara__deputados_orgaos

        union all

        select
            titulo
            , 'Órgão' as contexto
            , ingestion_date
        from stg_camara__orgaos_membros

        union all

        select
            titulo
            , 'Frente' as contexto
            , ingestion_date
        from stg_camara__frentes_membros

        union all

        select
            coalesce(json_extract_scalar(membro, '$.cargo'), 'Membro') as titulo
            , 'Grupo' as contexto
            , ingestion_date
        from stg_camara__grupos_membros
        cross join unnest(cast(json_parse(membros) as array(json))) as members (membro)
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    The source misspells the front coordinator, and the same title comes with different
    capitalization
    */
    , fixed as (
        select
            if(trim(titulo) = 'Coordernador', 'Coordenador', trim(titulo)) as titulo
            , contexto
            , ingestion_date
        from titles
    )

    , grouped as (
        select
            min(titulo) as titulo
            , contexto
            , max(ingestion_date) as ingestion_date
        from fixed
        where titulo <> ''
        group by
            lower(titulo)
            , contexto
    )

    , int_camara__comum_cargos as (
        select
            {{ dbt_utils.generate_surrogate_key(["lower(titulo)", "contexto"]) }} as sk_cargo
            , cast(titulo as varchar) as titulo
            , cast(contexto as varchar) as contexto
            , cast(lower(titulo) = 'presidente' as boolean) as e_presidencia
            , ingestion_date
        from grouped
    )

select *
from int_camara__comum_cargos
