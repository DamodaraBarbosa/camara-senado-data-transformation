with
    source as (
        select *
        from {{ source('eventos', 'eventos__pauta') }}
        {{ raw_sample_filter() }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    Items may change order or gain a vote between ingestions: only the latest agenda of each event counts
    */
    , ranked_snapshot as (
        select
            *
            , rank() over (
                partition by idevento
                order by ingestion_date desc
            ) as snapshot_rank
        from source
    )

    , latest_snapshot as (
        select *
        from ranked_snapshot
        where snapshot_rank = 1
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    idevento
                    , ordem
                    , urivotacao
                    , proposicaorelacionada_.id
                order by ingestion_date desc
            ) as row_num
        from latest_snapshot
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__eventos_pauta as (
        select
            cast(ordem as bigint) as ordem
            , cast(topico as varchar) as topico
            , cast(regime as varchar) as regime
            , cast(codregime as bigint) as cod_regime
            , cast(titulo as varchar) as titulo
            , cast(proposicao_.id as bigint) as id_proposicao
            , cast(proposicao_.uri as varchar) as proposicao_uri
            , cast(proposicao_.siglatipo as varchar) as proposicao_sigla_tipo
            , cast(proposicao_.codtipo as bigint) as proposicao_cod_tipo
            , cast(proposicao_.numero as bigint) as proposicao_numero
            , cast(proposicao_.ano as bigint) as proposicao_ano
            , cast(proposicao_.ementa as varchar) as proposicao_ementa
            , try(cast(from_iso8601_timestamp(proposicao_.dataapresentacao) as timestamp)) as proposicao_data_hora_apresentacao
            , cast(relator.id as bigint) as id_relator
            , cast(relator.uri as varchar) as relator_uri
            , cast(relator.nome as varchar) as relator_nome
            , cast(relator.siglapartido as varchar) as relator_sigla_partido
            , cast(relator.uripartido as varchar) as relator_uri_partido
            , cast(relator.siglauf as varchar) as relator_sigla_uf
            , cast(relator.idlegislatura as bigint) as id_legislatura_relator
            , cast(relator.urlfoto as varchar) as relator_url_foto
            , cast(relator.email as varchar) as relator_email
            , cast(textoparecer as varchar) as texto_parecer
            , cast(proposicaorelacionada_.id as bigint) as id_proposicao_relacionada
            , cast(proposicaorelacionada_.uri as varchar) as proposicao_relacionada_uri
            , cast(proposicaorelacionada_.siglatipo as varchar) as proposicao_relacionada_sigla_tipo
            , try_cast(proposicaorelacionada_.codtipo as bigint) as proposicao_relacionada_cod_tipo
            , try_cast(proposicaorelacionada_.numero as bigint) as proposicao_relacionada_numero
            , try_cast(proposicaorelacionada_.ano as bigint) as proposicao_relacionada_ano
            , cast(proposicaorelacionada_.ementa as varchar) as proposicao_relacionada_ementa
            , try(cast(from_iso8601_timestamp(proposicaorelacionada_.dataapresentacao) as timestamp)) as proposicao_relacionada_data_hora_apresentacao
            , cast(urivotacao as varchar) as uri_votacao
            , cast(situacaoitem as varchar) as situacao_item
            , cast(idevento as bigint) as id_evento
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__eventos_pauta
