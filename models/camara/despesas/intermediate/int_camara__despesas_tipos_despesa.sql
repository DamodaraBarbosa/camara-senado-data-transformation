with
    stg_camara__deputados_despesas as (
        select *
        from {{ ref("stg_camara__deputados_despesas") }}
    )

    , grouped as (
        select
            cod_sub_cota
            , max(tipo_despesa) as descricao
            , max(ingestion_date) as ingestion_date
        from stg_camara__deputados_despesas
        group by cod_sub_cota
    )

    , int_camara__despesas_tipos_despesa as (
        select
            {{ dbt_utils.generate_surrogate_key(["cod_sub_cota"]) }} as sk_tipo_despesa
            , cod_sub_cota
            , cast(descricao as varchar) as descricao
            , cast(descricao like 'PASSAGEM AÉREA%' as boolean) as passagem_aerea
            , ingestion_date
        from grouped
    )

select *
from int_camara__despesas_tipos_despesa
