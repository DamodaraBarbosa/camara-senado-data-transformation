with
    source as (
        select *
        from {{ source('votacoes', 'votacoes__ids') }}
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

    , stg_camara__votacoes_ids as (
        select
            cast(id as varchar) as id_votacao
            , cast(uri as varchar) as uri
            , try(cast(data as date)) as data
            , try(cast(from_iso8601_timestamp(datahoraregistro) as timestamp)) as data_hora_registro
            , cast(idorgao as bigint) as id_orgao
            , cast(uriorgao as varchar) as uri_orgao
            , cast(siglaorgao as varchar) as sigla_orgao
            , cast(idevento as bigint) as id_evento
            , cast(urievento as varchar) as uri_evento
            , cast(aprovacao as bigint) as aprovacao
            , cast(descricao as varchar) as descricao
            , cast(votossim as bigint) as votos_sim
            , cast(votosnao as bigint) as votos_nao
            , cast(votosoutros as bigint) as votos_outros
            , try(cast(from_iso8601_timestamp(datahoraultimaaberturavotacao) as timestamp)) as data_hora_ultima_abertura_votacao
            , cast(descultimaaberturavotacao as varchar) as desc_ultima_abertura_votacao
            , try(cast(from_iso8601_timestamp(ultimaapresentacaoproposicao.datahoraregistro) as timestamp)) as ultima_apresentacao_proposicao_data_hora_registro
            , cast(ultimaapresentacaoproposicao.descricao as varchar) as ultima_apresentacao_proposicao_descricao
            , cast(ultimaapresentacaoproposicao.uriproposicaocitada as varchar) as ultima_apresentacao_proposicao_uri_proposicao_citada
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(objetospossiveis as varchar) as objetos_possiveis
            , cast(proposicoesafetadas as varchar) as proposicoes_afetadas
            , cast(efeitosregistrados as varchar) as efeitos_registrados
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__votacoes_ids
