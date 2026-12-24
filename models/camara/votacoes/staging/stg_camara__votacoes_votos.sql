with
    source as (
        select *
        from {{ source('votacoes', 'votacoes__votos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    votacao_id
                    , deputado_.id
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__votacoes_votos as (
        select
            cast(votacao_id as varchar) as id_votacao
            , cast(urivotacao as varchar) as uri_votacao
            , cast(tipovoto as varchar) as tipo_voto
            , try(cast(from_iso8601_timestamp(dataregistrovoto) as timestamp)) as data_hora_registro_voto
            , cast(deputado_.id as bigint) as id_deputado
            , cast(deputado_.uri as varchar) as deputado_uri
            , cast(deputado_.nome as varchar) as deputado_nome
            , cast(deputado_.siglapartido as varchar) as deputado_sigla_partido
            , cast(deputado_.uripartido as varchar) as deputado_uri_partido
            , cast(deputado_.siglauf as varchar) as deputado_sigla_uf
            , cast(deputado_.idlegislatura as bigint) as id_legislatura_deputado
            , cast(deputado_.urlfoto as varchar) as deputado_url_foto
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__votacoes_votos
