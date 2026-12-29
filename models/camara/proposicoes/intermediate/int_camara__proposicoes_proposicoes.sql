with
    stg_camara__proposicoes_ids as (
        select *
        from {{ ref("stg_camara__proposicoes_ids") }}
    )

    , int_camara__proposicoes_proposicoes as (
        select
            {{ dbt_utils.generate_surrogate_key(["id_proposicao"]) }} as sk_proposicao
            , id_proposicao
            , sigla_tipo
            , descricao_tipo
            , numero
            , ano
            , ementa
            , status_proposicao_descricao_situacao as situacao_atual
            , status_proposicao_regime as regime_tramitacao
            , cast(coalesce(status_proposicao_descricao_situacao = 'Transformado em Norma Jurídica', false) as boolean) as virou_lei
            , cast(coalesce(status_proposicao_uri_relator, '') = '' as boolean) as sem_relator
            , ingestion_date
        from stg_camara__proposicoes_ids
    )

select *
from int_camara__proposicoes_proposicoes
