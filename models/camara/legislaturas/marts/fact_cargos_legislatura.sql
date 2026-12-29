with
    int_camara__legislaturas_cargos as (
        select *
        from {{ ref("int_camara__legislaturas_cargos") }}
    )

    , fact_cargos_legislatura as (
        select
            sk_cargo_legislatura
            , sk_deputado
            , id_deputado
            , sk_legislatura
            , id_legislatura
            , sk_cargo
            , titulo
            , contexto
            , sk_partido
            , id_partido
            , sigla_partido
            , sk_data_inicio
            , data_inicio
            , sk_data_fim
            , data_fim
            , bancada_tipo
            , bancada_nome
            , ingestion_date
        from int_camara__legislaturas_cargos
    )

select *
from fact_cargos_legislatura
