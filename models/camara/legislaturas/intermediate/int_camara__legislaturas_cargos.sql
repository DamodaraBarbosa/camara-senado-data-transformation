with
    stg_camara__legislaturas_mesa as (
        select *
        from {{ ref("stg_camara__legislaturas_mesa") }}
    )

    , stg_camara__legislaturas_lideres as (
        select *
        from {{ ref("stg_camara__legislaturas_lideres") }}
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

    , int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , records as (
        select
            id_deputado
            , id_legislatura
            , trim(titulo) as titulo
            , 'Mesa' as contexto
            , sigla_partido
            , data_inicio
            , data_fim
            , cast(null as varchar) as bancada_tipo
            , cast(null as varchar) as bancada_nome
            , ingestion_date
        from stg_camara__legislaturas_mesa

        union all

        select
            id_deputado
            , id_legislatura
            , trim(titulo) as titulo
            , 'Liderança' as contexto
            , parlamentar_sigla_partido as sigla_partido
            , data_inicio
            , data_fim
            , bancada_tipo
            , bancada_nome
            , ingestion_date
        from stg_camara__legislaturas_lideres
    )

    , int_camara__legislaturas_cargos as (
        select
            {{ dbt_utils.generate_surrogate_key(["records.id_deputado", "records.contexto", "lower(records.titulo)", "records.bancada_tipo", "records.bancada_nome", "records.data_inicio"]) }} as sk_cargo_legislatura
            , deputados.sk_deputado
            , records.id_deputado
            , legislaturas.sk_legislatura
            , records.id_legislatura
            , cargos.sk_cargo
            , cargos.titulo
            , records.contexto
            , partidos.sk_partido
            , partidos.id_partido
            , records.sigla_partido
            , inicio.sk_data as sk_data_inicio
            , records.data_inicio
            , fim.sk_data as sk_data_fim
            , records.data_fim
            , records.bancada_tipo
            , records.bancada_nome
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
        left join int_camara__legislaturas_legislaturas as legislaturas
            on records.id_legislatura = legislaturas.id_legislatura
    )

select *
from int_camara__legislaturas_cargos
