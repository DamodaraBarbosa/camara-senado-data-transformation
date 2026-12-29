with
    stg_camara__eventos_ids as (
        select *
        from {{ ref("stg_camara__eventos_ids") }}
    )

    , types as (
        select
            trim(descricao_tipo) as descricao
            , max(ingestion_date) as ingestion_date
        from stg_camara__eventos_ids
        where trim(descricao_tipo) <> ''
        group by trim(descricao_tipo)
    )

    , int_camara__eventos_tipos_evento as (
        select
            {{ dbt_utils.generate_surrogate_key(["descricao"]) }} as sk_tipo_evento
            , cast(descricao as varchar) as descricao
            , cast(descricao like 'Sessão%' or descricao = 'Comissão Geral' as boolean) as sessao_plenario
            , ingestion_date
        from types
    )

select *
from int_camara__eventos_tipos_evento
