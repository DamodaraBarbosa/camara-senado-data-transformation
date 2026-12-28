with
    int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , dim_legislaturas as (
        select
            sk_legislatura
            , id_legislatura
            , data_inicio
            , data_fim
            , ingestion_date
        from int_camara__legislaturas_legislaturas
    )

select *
from dim_legislaturas
