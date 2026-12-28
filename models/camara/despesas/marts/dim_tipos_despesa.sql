with
    int_camara__despesas_tipos_despesa as (
        select *
        from {{ ref("int_camara__despesas_tipos_despesa") }}
    )

    , dim_tipos_despesa as (
        select
            sk_tipo_despesa
            , cod_sub_cota
            , descricao
            , passagem_aerea
            , ingestion_date
        from int_camara__despesas_tipos_despesa
    )

select *
from dim_tipos_despesa
