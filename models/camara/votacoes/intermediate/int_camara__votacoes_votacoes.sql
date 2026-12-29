with
    stg_camara__votacoes_ids as (
        select *
        from {{ ref("stg_camara__votacoes_ids") }}
    )

    , stg_camara__votacoes_votos as (
        select *
        from {{ ref("stg_camara__votacoes_votos") }}
    )

    , stg_camara__votacoes_orientacoes as (
        select *
        from {{ ref("stg_camara__votacoes_orientacoes") }}
    )

    , int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    , int_camara__orgaos_orgaos as (
        select *
        from {{ ref("int_camara__orgaos_orgaos") }}
    )

    , int_camara__proposicoes_proposicoes as (
        select *
        from {{ ref("int_camara__proposicoes_proposicoes") }}
    )

    , int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , nominal as (
        select distinct id_votacao
        from stg_camara__votacoes_votos
    )

    , government as (
        select
            id_votacao
            , max(orientacao) as orientacao_governo
        from stg_camara__votacoes_orientacoes
        where sigla_bancada = 'Governo'
        group by id_votacao
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-29
    The source has no proposition column: the voting id starts with the proposition id
    */
    , records as (
        select
            votacoes.*
            , try_cast(split_part(votacoes.id_votacao, '-', 1) as bigint) as id_proposicao_prefixo
            , cast(votacoes.aprovacao = 1 as boolean) as aprovada
        from stg_camara__votacoes_ids as votacoes
    )

    , int_camara__votacoes_votacoes as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_votacao"]) }} as sk_votacao
            , records.id_votacao
            , calendario.sk_data
            , records.data
            , orgaos.sk_orgao
            , records.id_orgao
            , proposicoes.sk_proposicao
            , proposicoes.id_proposicao
            , legislaturas.sk_legislatura
            , records.id_legislatura
            , cast(coalesce(records.sigla_orgao = 'PLEN', false) as boolean) as plenario
            , cast(nominal.id_votacao is not null as boolean) as nominal
            , records.aprovada
            , records.votos_sim
            , records.votos_nao
            , records.votos_outros
            , government.orientacao_governo
            , cast(case
                when government.orientacao_governo = 'Sim' then records.aprovada
                when government.orientacao_governo = 'Não' then not records.aprovada
            end as boolean) as governo_venceu
            , records.ingestion_date
        from records
        left join nominal
            on records.id_votacao = nominal.id_votacao
        left join government
            on records.id_votacao = government.id_votacao
        left join int_camara__comum_calendario as calendario
            on records.data = calendario.data
        left join int_camara__orgaos_orgaos as orgaos
            on records.id_orgao = orgaos.id_orgao
        left join int_camara__proposicoes_proposicoes as proposicoes
            on records.id_proposicao_prefixo = proposicoes.id_proposicao
        left join int_camara__legislaturas_legislaturas as legislaturas
            on records.id_legislatura = legislaturas.id_legislatura
    )

select *
from int_camara__votacoes_votacoes
