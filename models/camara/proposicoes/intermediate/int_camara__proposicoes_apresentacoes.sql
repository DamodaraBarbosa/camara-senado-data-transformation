with
    stg_camara__proposicoes_ids as (
        select *
        from {{ ref("stg_camara__proposicoes_ids") }}
    )

    , int_camara__proposicoes_proposicoes as (
        select *
        from {{ ref("int_camara__proposicoes_proposicoes") }}
    )

    , int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    , int_camara__orgaos_orgaos as (
        select *
        from {{ ref("int_camara__orgaos_orgaos") }}
    )

    , int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , records as (
        select
            id_proposicao
            , cast(data_hora_apresentacao as date) as data_apresentacao
            , id_orgao_status_proposicao as id_orgao
            , ingestion_date
        from stg_camara__proposicoes_ids
    )

    , int_camara__proposicoes_apresentacoes as (
        select
            proposicoes.sk_proposicao
            , records.id_proposicao
            , calendario.sk_data
            , records.data_apresentacao
            , orgaos.sk_orgao
            , records.id_orgao
            , legislaturas.sk_legislatura
            , legislaturas.id_legislatura
            , cast(1 as integer) as qtd
            , records.ingestion_date
        from records
        left join int_camara__proposicoes_proposicoes as proposicoes
            on records.id_proposicao = proposicoes.id_proposicao
        left join int_camara__comum_calendario as calendario
            on records.data_apresentacao = calendario.data
        left join int_camara__orgaos_orgaos as orgaos
            on records.id_orgao = orgaos.id_orgao
        left join int_camara__legislaturas_legislaturas as legislaturas
            on records.data_apresentacao between legislaturas.data_inicio and legislaturas.data_fim
    )

select *
from int_camara__proposicoes_apresentacoes
