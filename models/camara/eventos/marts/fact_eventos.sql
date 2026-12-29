with
    int_camara__eventos_eventos as (
        select *
        from {{ ref("int_camara__eventos_eventos") }}
    )

    , fact_eventos as (
        select
            sk_evento_orgao
            , id_evento
            , sk_data
            , data
            , sk_horario
            , hora
            , sk_orgao
            , id_orgao
            , sk_tipo_evento
            , tipo_evento
            , sk_legislatura
            , id_legislatura
            , situacao
            , local
            , cancelado
            , ingestion_date
        from int_camara__eventos_eventos
    )

select *
from fact_eventos
