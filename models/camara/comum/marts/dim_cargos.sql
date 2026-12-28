with
    int_camara__comum_cargos as (
        select *
        from {{ ref("int_camara__comum_cargos") }}
    )

    , dim_cargos as (
        select
            sk_cargo
            , titulo
            , contexto
            , e_presidencia
            , ingestion_date
        from int_camara__comum_cargos
    )

select *
from dim_cargos
