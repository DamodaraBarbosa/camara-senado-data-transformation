with
    source as (
        select *
        from {{ source('proposicoes', 'proposicoes__ids') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by id
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__proposicoes_ids as (
        select
            cast(id as bigint) as id_proposicao
            , cast(uri as varchar) as uri
            , cast(siglatipo as varchar) as sigla_tipo
            , cast(codtipo as bigint) as cod_tipo
            , cast(numero as bigint) as numero
            , cast(ano as bigint) as ano
            , cast(descricaotipo as varchar) as descricao_tipo
            , cast(ementa as varchar) as ementa
            , cast(ementadetalhada as varchar) as ementa_detalhada
            , cast(keywords as varchar) as keywords
            , try(cast(from_iso8601_timestamp(dataapresentacao) as timestamp)) as data_hora_apresentacao
            , cast(uriorgaonumerador as varchar) as uri_orgao_numerador
            , cast(uripropanterior as varchar) as uri_prop_anterior
            , cast(uripropprincipal as varchar) as uri_prop_principal
            , cast(uripropposterior as varchar) as uri_prop_posterior
            , cast(urlinteiroteor as varchar) as url_inteiro_teor
            , cast(urnfinal as varchar) as urn_final
            , cast(uriautores as varchar) as uri_autores
            , try(cast(from_iso8601_timestamp(statusproposicao.datahora) as timestamp)) as status_proposicao_data_hora
            , cast(statusproposicao.sequencia as bigint) as status_proposicao_sequencia
            , cast(statusproposicao.siglaorgao as varchar) as status_proposicao_sigla_orgao
            , cast(statusproposicao.uriorgao as varchar) as status_proposicao_uri_orgao
            , cast(statusproposicao.idorgao as bigint) as id_orgao_status_proposicao
            , cast(statusproposicao.urirelator as varchar) as status_proposicao_uri_relator
            , cast(statusproposicao.regime as varchar) as status_proposicao_regime
            , cast(statusproposicao.descricaotramitacao as varchar) as status_proposicao_descricao_tramitacao
            , cast(statusproposicao.codtipotramitacao as bigint) as status_proposicao_cod_tipo_tramitacao
            , cast(statusproposicao.descricaosituacao as varchar) as status_proposicao_descricao_situacao
            , cast(statusproposicao.codsituacao as bigint) as status_proposicao_cod_situacao
            , cast(statusproposicao.despacho as varchar) as status_proposicao_despacho
            , cast(statusproposicao.apreciacao as varchar) as status_proposicao_apreciacao
            , cast(statusproposicao.url as varchar) as status_proposicao_url
            , cast(statusproposicao.ambito as varchar) as status_proposicao_ambito
            , cast(justificativa as varchar) as justificativa
            , cast(texto as varchar) as texto
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__proposicoes_ids
