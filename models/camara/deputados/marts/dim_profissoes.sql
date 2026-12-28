with
    int_camara__deputados_profissoes as (
        select *
        from {{ ref("int_camara__deputados_profissoes") }}
    )

    , dim_profissoes as (
        select
            sk_profissao
            , titulo
            , tipo
            , ingestion_date
        from int_camara__deputados_profissoes
    )

select *
from dim_profissoes
