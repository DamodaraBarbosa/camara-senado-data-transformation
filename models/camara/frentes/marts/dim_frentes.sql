with
    int_camara__frentes_frentes as (
        select *
        from {{ ref("int_camara__frentes_frentes") }}
    )

    , dim_frentes as (
        select
            sk_frente
            , id_frente
            , titulo
            , tema
            , mista
            , ingestion_date
        from int_camara__frentes_frentes
    )

select *
from dim_frentes
