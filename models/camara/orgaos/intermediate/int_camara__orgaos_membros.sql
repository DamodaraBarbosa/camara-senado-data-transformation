with
    stg_camara__deputados_orgaos as (
        select *
        from {{ ref("stg_camara__deputados_orgaos") }}
    )

    , stg_camara__orgaos_membros as (
        select *
        from {{ ref("stg_camara__orgaos_membros") }}
    )

    , stg_camara__deputados_ids as (
        select *
        from {{ ref("stg_camara__deputados_ids") }}
    )

    , int_camara__orgaos_orgaos as (
        select *
        from {{ ref("int_camara__orgaos_orgaos") }}
    )

    , int_camara__deputados_deputados as (
        select *
        from {{ ref("int_camara__deputados_deputados") }}
    )

    , int_camara__comum_cargos as (
        select *
        from {{ ref("int_camara__comum_cargos") }}
    )

    , int_camara__partidos_partidos as (
        select *
        from {{ ref("int_camara__partidos_partidos") }}
    )

    , int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Each source has memberships that the other one lacks, so both are joined. Only the list by
    body has the party, sometimes cut at eight letters; without it, the current party is used
    */
    , joined as (
        select
            coalesce(deputado.id_deputado, orgao.id_deputado) as id_deputado
            , coalesce(deputado.id_orgao, orgao.id_orgao) as id_orgao
            , trim(coalesce(deputado.titulo, orgao.titulo)) as titulo
            , coalesce(deputado.data_inicio, orgao.data_inicio) as data_inicio
            , if(deputado.id_deputado is null, orgao.data_fim, deputado.data_fim) as data_fim
            , orgao.sigla_partido
            , coalesce(deputado.ingestion_date, orgao.ingestion_date) as ingestion_date
        from stg_camara__deputados_orgaos as deputado
        full join stg_camara__orgaos_membros as orgao
            on deputado.id_deputado = orgao.id_deputado
            and deputado.id_orgao = orgao.id_orgao
            and deputado.titulo = orgao.titulo
            and deputado.data_inicio = orgao.data_inicio
    )

    , records as (
        select
            joined.id_deputado
            , joined.id_orgao
            , joined.titulo
            , 'Órgão' as contexto
            , case coalesce(joined.sigla_partido, atual.ultimo_status_sigla_partido) when 'REPUBLIC' then 'REPUBLICANOS' when 'SOLIDARI' then 'SOLIDARIEDADE' else coalesce(joined.sigla_partido, atual.ultimo_status_sigla_partido) end as sigla_partido
            , joined.data_inicio
            , joined.data_fim
            , joined.ingestion_date
        from joined
        left join stg_camara__deputados_ids as atual
            on joined.id_deputado = atual.id_deputado
    )

    , int_camara__orgaos_membros as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_deputado", "records.id_orgao", "records.titulo", "records.data_inicio"]) }} as sk_membro_orgao
            , deputados.sk_deputado
            , records.id_deputado
            , orgaos.sk_orgao
            , records.id_orgao
            , cargos.sk_cargo
            , cargos.titulo
            , partidos.sk_partido
            , partidos.id_partido
            , records.sigla_partido
            , inicio.sk_data as sk_data_inicio
            , records.data_inicio
            , fim.sk_data as sk_data_fim
            , records.data_fim
            , cast(records.data_fim is null or records.data_fim >= cast(records.ingestion_date as date) as boolean) as vigente
            , records.ingestion_date
        from records
        left join int_camara__deputados_deputados as deputados
            on records.id_deputado = deputados.id_deputado
        left join int_camara__comum_cargos as cargos
            on lower(records.titulo) = lower(cargos.titulo)
            and records.contexto = cargos.contexto
        left join int_camara__partidos_partidos as partidos
            on records.sigla_partido = partidos.sigla
        left join int_camara__comum_calendario as inicio
            on records.data_inicio = inicio.data
        left join int_camara__comum_calendario as fim
            on records.data_fim = fim.data
        left join int_camara__orgaos_orgaos as orgaos
            on records.id_orgao = orgaos.id_orgao
    )

select *
from int_camara__orgaos_membros
