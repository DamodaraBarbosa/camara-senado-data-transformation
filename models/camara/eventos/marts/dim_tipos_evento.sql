with
    int_camara__eventos_tipos_evento as (
        select *
        from {{ ref("int_camara__eventos_tipos_evento") }}
    )

    , dim_tipos_evento as (
        select
            sk_tipo_evento
            , descricao
            , sessao_plenario
            , ingestion_date
        from int_camara__eventos_tipos_evento
    )

select *
from dim_tipos_evento
