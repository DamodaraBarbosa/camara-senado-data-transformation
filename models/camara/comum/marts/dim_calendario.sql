with
    int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    , dim_calendario as (
        select
            sk_data
            , data
            , ano
            , mes
            , nome_mes
            , dia_semana
            , ano_eleitoral
            , periodo_comparavel
            , ingestion_date
        from int_camara__comum_calendario
    )

select *
from dim_calendario
