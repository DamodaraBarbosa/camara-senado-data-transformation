with
    source as (
        select *
        from {{ source('eventos', 'eventos__orgaos') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    id
                    , idevento
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__eventos_orgaos as (
        select
            cast(id as bigint) as id_orgao
            , cast(uri as varchar) as uri
            , cast(sigla as varchar) as sigla
            , cast(nome as varchar) as nome
            , cast(apelido as varchar) as apelido
            , cast(codtipoorgao as bigint) as cod_tipo_orgao
            , cast(tipoorgao as varchar) as tipo_orgao
            , cast(nomepublicacao as varchar) as nome_publicacao
            , cast(nomeresumido as varchar) as nome_resumido
            , cast(idevento as bigint) as id_evento
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__eventos_orgaos
