with
    stg_camara__orgaos_ids as (
        select *
        from {{ ref("stg_camara__orgaos_ids") }}
    )

    , stg_camara__deputados_orgaos as (
        select *
        from {{ ref("stg_camara__deputados_orgaos") }}
    )

    , stg_camara__eventos_orgaos as (
        select *
        from {{ ref("stg_camara__eventos_orgaos") }}
    )

    , stg_camara__orgaos_membros as (
        select *
        from {{ ref("stg_camara__orgaos_membros") }}
    )

    , stg_camara__proposicoes_ids as (
        select *
        from {{ ref("stg_camara__proposicoes_ids") }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Some bodies of events or memberships are not in the list of bodies: the events inform the
    type, the memberships only acronym and name, the status of the propositions only the acronym
    */
    , sources as (
        select
            id_orgao
            , sigla
            , nome
            , tipo_orgao
            , 1 as priority
            , ingestion_date
        from stg_camara__orgaos_ids

        union all

        select
            id_orgao
            , sigla
            , nome
            , tipo_orgao
            , 2 as priority
            , ingestion_date
        from stg_camara__eventos_orgaos

        union all

        select
            id_orgao
            , sigla_orgao as sigla
            , nome_orgao as nome
            , cast(null as varchar) as tipo_orgao
            , 3 as priority
            , ingestion_date
        from stg_camara__deputados_orgaos

        union all

        select
            id_orgao
            , sigla_orgao as sigla
            , nome_orgao as nome
            , cast(null as varchar) as tipo_orgao
            , 4 as priority
            , ingestion_date
        from stg_camara__orgaos_membros

        union all

        select
            id_orgao_status_proposicao as id_orgao
            , status_proposicao_sigla_orgao as sigla
            , cast(null as varchar) as nome
            , cast(null as varchar) as tipo_orgao
            , 5 as priority
            , ingestion_date
        from stg_camara__proposicoes_ids
        where id_orgao_status_proposicao is not null
    )

    , ranked as (
        select
            *
            , row_number() over (
                partition by id_orgao
                order by
                    priority
                    , ingestion_date desc
                    , nome
            ) as row_num
        from sources
    )

    , int_camara__orgaos_orgaos as (
        select
            {{ dbt_utils.generate_surrogate_key(["id_orgao"]) }} as sk_orgao
            , id_orgao
            , sigla
            , nome
            , tipo_orgao
            , cast(coalesce(tipo_orgao = 'Comissão Medida Provisória', sigla like 'MPV%', false) as boolean) as comissao_mp
            , ingestion_date
        from ranked
        where row_num = 1
    )

select *
from int_camara__orgaos_orgaos
