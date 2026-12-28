with
    int_camara__deputados_deputados_profissoes as (
        select *
        from {{ ref("int_camara__deputados_deputados_profissoes") }}
    )

    , bridge_deputados_profissoes as (
        select
            sk_deputado_profissao
            , sk_deputado
            , id_deputado
            , sk_profissao
            , titulo
            , tipo
            , ingestion_date
        from int_camara__deputados_deputados_profissoes
    )

select *
from bridge_deputados_profissoes
