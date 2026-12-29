with
    stg_camara__frentes_membros as (
        select *
        from {{ ref("stg_camara__frentes_membros") }}
    )

    , int_camara__frentes_frentes as (
        select *
        from {{ ref("int_camara__frentes_frentes") }}
    )

    , stg_camara__frentes_ids as (
        select *
        from {{ ref("stg_camara__frentes_ids") }}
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

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Rows with the misspelled title come without deputy id, only with a free text name: they are
    kept, with a null deputy, and the name tells them apart
    */
    , records as (
        select
            membros.id_deputado
            , membros.id_frente
            , if(trim(membros.titulo) = 'Coordernador', 'Coordenador', trim(membros.titulo)) as titulo
            , if(membros.id_deputado is null, membros.nome) as nome_sem_id
            , max(frentes.id_legislatura) as id_legislatura
            , max(membros.ingestion_date) as ingestion_date
        from stg_camara__frentes_membros as membros
        left join stg_camara__frentes_ids as frentes
            on membros.id_frente = frentes.id_frente
        group by
            membros.id_deputado
            , membros.id_frente
            , if(trim(membros.titulo) = 'Coordernador', 'Coordenador', trim(membros.titulo))
            , if(membros.id_deputado is null, membros.nome)
    )

    , int_camara__frentes_membros as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_deputado", "records.id_frente", "records.titulo", "records.nome_sem_id"]) }} as sk_membro_frente
            , deputados.sk_deputado
            , records.id_deputado
            , frentes.sk_frente
            , records.id_frente
            , legislaturas.sk_legislatura
            , records.id_legislatura
            , cargos.sk_cargo
            , cargos.titulo
            , partidos.sk_partido
            , partidos.id_partido
            , atual.ultimo_status_sigla_partido as sigla_partido
            , records.nome_sem_id
            , records.ingestion_date
        from records
        left join stg_camara__deputados_ids as atual
            on records.id_deputado = atual.id_deputado
            and records.id_legislatura = atual.id_legislatura_ultimo_status
        left join int_camara__deputados_deputados as deputados
            on records.id_deputado = deputados.id_deputado
        left join int_camara__comum_cargos as cargos
            on lower(records.titulo) = lower(cargos.titulo)
            and cargos.contexto = 'Frente'
        left join int_camara__partidos_partidos as partidos
            on atual.ultimo_status_sigla_partido = partidos.sigla
        left join int_camara__legislaturas_legislaturas as legislaturas
            on records.id_legislatura = legislaturas.id_legislatura
        left join int_camara__frentes_frentes as frentes
            on records.id_frente = frentes.id_frente
    )

select *
from int_camara__frentes_membros
