with
    stg_camara__grupos_membros as (
        select *
        from {{ ref("stg_camara__grupos_membros") }}
    )

    , int_camara__grupos_grupos as (
        select *
        from {{ ref("int_camara__grupos_grupos") }}
    )

    , int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    , stg_camara__deputados_ids as (
        select *
        from {{ ref("stg_camara__deputados_ids") }}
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

    , int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , unpacked as (
        select
            id_grupo
            , json_extract_scalar(membro, '$.uri') as uri
            , json_extract_scalar(membro, '$.cargo') as cargo
            , json_extract_scalar(membro, '$.idlegislatura') as id_legislatura
            , json_extract_scalar(membro, '$.datainicio') as data_inicio
            , json_extract_scalar(membro, '$.datafim') as data_fim
            , ingestion_date
        from stg_camara__grupos_membros
        cross join unnest(cast(json_parse(membros) as array(json))) as members (membro)
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Senators are also members of the groups: only the deputies belong to this fact
    */
    , records as (
        select
            try_cast(regexp_extract(uri, '/deputados/(\d+)', 1) as bigint) as id_deputado
            , id_grupo
            , trim(coalesce(cargo, 'Membro')) as titulo
            , try_cast(id_legislatura as bigint) as id_legislatura
            , try(cast(from_iso8601_timestamp(data_inicio) as date)) as data_inicio
            , try(cast(from_iso8601_timestamp(data_fim) as date)) as data_fim
            , ingestion_date
        from unpacked
        where uri like '%/deputados/%'
    )

    , int_camara__grupos_membros as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_deputado", "records.id_grupo", "records.titulo", "records.data_inicio"]) }} as sk_membro_grupo
            , deputados.sk_deputado
            , records.id_deputado
            , grupos.sk_grupo
            , records.id_grupo
            , legislaturas.sk_legislatura
            , records.id_legislatura
            , cargos.sk_cargo
            , cargos.titulo
            , partidos.sk_partido
            , partidos.id_partido
            , atual.ultimo_status_sigla_partido as sigla_partido
            , inicio.sk_data as sk_data_inicio
            , records.data_inicio
            , fim.sk_data as sk_data_fim
            , records.data_fim
            , records.ingestion_date
        from records
        left join stg_camara__deputados_ids as atual
            on records.id_deputado = atual.id_deputado
            and records.id_legislatura = atual.id_legislatura_ultimo_status
        left join int_camara__deputados_deputados as deputados
            on records.id_deputado = deputados.id_deputado
        left join int_camara__comum_cargos as cargos
            on lower(records.titulo) = lower(cargos.titulo)
            and cargos.contexto = 'Grupo'
        left join int_camara__partidos_partidos as partidos
            on atual.ultimo_status_sigla_partido = partidos.sigla
        left join int_camara__legislaturas_legislaturas as legislaturas
            on records.id_legislatura = legislaturas.id_legislatura
        left join int_camara__grupos_grupos as grupos
            on records.id_grupo = grupos.id_grupo
        left join int_camara__comum_calendario as inicio
            on records.data_inicio = inicio.data
        left join int_camara__comum_calendario as fim
            on records.data_fim = fim.data
    )

select *
from int_camara__grupos_membros
