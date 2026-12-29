with
    stg_camara__votacoes_votos as (
        select *
        from {{ ref("stg_camara__votacoes_votos") }}
    )

    , stg_camara__votacoes_orientacoes as (
        select *
        from {{ ref("stg_camara__votacoes_orientacoes") }}
    )

    , seed_bancadas as (
        select *
        from {{ ref("seed_bancadas") }}
    )

    , int_camara__votacoes_votacoes as (
        select *
        from {{ ref("int_camara__votacoes_votacoes") }}
    )

    , int_camara__deputados_deputados as (
        select *
        from {{ ref("int_camara__deputados_deputados") }}
    )

    , int_camara__partidos_partidos as (
        select *
        from {{ ref("int_camara__partidos_partidos") }}
    )

    , int_camara__comum_ufs as (
        select *
        from {{ ref("int_camara__comum_ufs") }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-29
    Parties also orient through federations and blocks. The orientation of the party itself
    wins over the one of its federation, which wins over the one of its block
    */
    , orientations as (
        select
            orientacoes.id_votacao
            , upper(coalesce(seed_bancadas.sigla_partido, orientacoes.sigla_bancada)) as sigla_partido
            , orientacoes.orientacao
            , row_number() over (
                partition by
                    orientacoes.id_votacao
                    , upper(coalesce(seed_bancadas.sigla_partido, orientacoes.sigla_bancada))
                order by
                    coalesce(seed_bancadas.prioridade, 1)
                    , orientacoes.sigla_bancada
            ) as row_num
        from stg_camara__votacoes_orientacoes as orientacoes
        left join seed_bancadas
            on orientacoes.sigla_bancada = seed_bancadas.sigla_bancada
        where orientacoes.orientacao is not null
    )

    , records as (
        select
            votos.id_votacao
            , votos.id_deputado
            , votos.tipo_voto as voto
            , votos.deputado_sigla_partido as sigla_partido
            , votos.deputado_sigla_uf as sigla_uf
            , orientations.orientacao as orientacao_partido
            , votacoes.sk_votacao
            , votacoes.sk_data
            , votacoes.data
            , votacoes.orientacao_governo
            , votos.ingestion_date
        from stg_camara__votacoes_votos as votos
        left join orientations
            on votos.id_votacao = orientations.id_votacao
            and upper(votos.deputado_sigla_partido) = orientations.sigla_partido
            and orientations.row_num = 1
        left join int_camara__votacoes_votacoes as votacoes
            on votos.id_votacao = votacoes.id_votacao
    )

    , int_camara__votacoes_votos as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_votacao", "records.id_deputado"]) }} as sk_voto
            , records.sk_votacao
            , records.id_votacao
            , records.sk_data
            , records.data
            , deputados.sk_deputado
            , records.id_deputado
            , partidos.sk_partido
            , partidos.id_partido
            , records.sigla_partido
            , ufs.sk_uf
            , records.sigla_uf
            , records.voto
            , records.orientacao_partido
            , records.orientacao_governo
            , cast(case
                when records.voto in ('Sim', 'Não', 'Obstrução', 'Abstenção')
                    and records.orientacao_partido in ('Sim', 'Não', 'Obstrução')
                    then records.voto = records.orientacao_partido
            end as boolean) as seguiu_partido
            , cast(case
                when records.voto in ('Sim', 'Não', 'Obstrução', 'Abstenção')
                    and records.orientacao_governo in ('Sim', 'Não', 'Obstrução')
                    then records.voto = records.orientacao_governo
            end as boolean) as seguiu_governo
            , records.ingestion_date
        from records
        left join int_camara__deputados_deputados as deputados
            on records.id_deputado = deputados.id_deputado
        left join int_camara__partidos_partidos as partidos
            on records.sigla_partido = partidos.sigla
        left join int_camara__comum_ufs as ufs
            on records.sigla_uf = ufs.sigla_uf
    )

select *
from int_camara__votacoes_votos
