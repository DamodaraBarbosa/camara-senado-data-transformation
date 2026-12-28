with
    int_camara__partidos_partidos as (
        select *
        from {{ ref("int_camara__partidos_partidos") }}
    )

    , dim_partidos as (
        select
            sk_partido
            , id_partido
            , sigla
            , nome
            , id_legislatura_status
            , status_situacao
            , lider_nome
            , lider_url_foto
            , url_logo
            , federacao
            , ingestion_date
        from int_camara__partidos_partidos
    )

select *
from dim_partidos
