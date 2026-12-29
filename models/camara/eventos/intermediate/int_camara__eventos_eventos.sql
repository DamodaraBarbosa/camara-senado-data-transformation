with
    stg_camara__eventos_ids as (
        select *
        from {{ ref("stg_camara__eventos_ids") }}
    )

    , stg_camara__eventos_orgaos as (
        select *
        from {{ ref("stg_camara__eventos_orgaos") }}
    )

    , int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    , int_camara__comum_horarios as (
        select *
        from {{ ref("int_camara__comum_horarios") }}
    )

    , int_camara__orgaos_orgaos as (
        select *
        from {{ ref("int_camara__orgaos_orgaos") }}
    )

    , int_camara__eventos_tipos_evento as (
        select *
        from {{ ref("int_camara__eventos_tipos_evento") }}
    )

    , int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , records as (
        select
            eventos.id_evento
            , orgaos.id_orgao
            , trim(eventos.descricao_tipo) as tipo_evento
            , cast(eventos.data_hora_inicio as date) as data
            , date_format(eventos.data_hora_inicio, '%H:%i') as hora
            , eventos.situacao
            , coalesce(nullif(trim(eventos.local_camara_nome), ''), nullif(trim(eventos.local_externo), '')) as local
            , eventos.ingestion_date
        from stg_camara__eventos_ids as eventos
        left join stg_camara__eventos_orgaos as orgaos
            on eventos.id_evento = orgaos.id_evento
    )

    , int_camara__eventos_eventos as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_evento", "records.id_orgao"]) }} as sk_evento_orgao
            , records.id_evento
            , calendario.sk_data
            , records.data
            , horarios.sk_horario
            , records.hora
            , orgaos.sk_orgao
            , records.id_orgao
            , tipos.sk_tipo_evento
            , records.tipo_evento
            , legislaturas.sk_legislatura
            , legislaturas.id_legislatura
            , records.situacao
            , records.local
            , cast(coalesce(records.situacao = 'Cancelada', false) as boolean) as cancelado
            , records.ingestion_date
        from records
        left join int_camara__comum_calendario as calendario
            on records.data = calendario.data
        left join int_camara__comum_horarios as horarios
            on records.hora = horarios.hora
        left join int_camara__orgaos_orgaos as orgaos
            on records.id_orgao = orgaos.id_orgao
        left join int_camara__eventos_tipos_evento as tipos
            on records.tipo_evento = tipos.descricao
        left join int_camara__legislaturas_legislaturas as legislaturas
            on records.data between legislaturas.data_inicio and legislaturas.data_fim
    )

select *
from int_camara__eventos_eventos
