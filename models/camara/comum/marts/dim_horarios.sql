with
    int_camara__comum_horarios as (
        select *
        from {{ ref("int_camara__comum_horarios") }}
    )

    , dim_horarios as (
        select
            sk_horario
            , hora
            , turno
            , ingestion_date
        from int_camara__comum_horarios
    )

select *
from dim_horarios
