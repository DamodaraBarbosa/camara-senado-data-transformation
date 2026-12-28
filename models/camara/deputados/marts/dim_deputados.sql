with
    int_camara__deputados_deputados as (
        select *
        from {{ ref("int_camara__deputados_deputados") }}
    )

    , dim_deputados as (
        select
            sk_deputado
            , id_deputado
            , nome_parlamentar
            , sexo
            , escolaridade
            , faixa_etaria
            , situacao_atual
            , url_foto
            , ingestion_date
        from int_camara__deputados_deputados
    )

select *
from dim_deputados
