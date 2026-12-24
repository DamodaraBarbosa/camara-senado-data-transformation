with
    source as (
        select *
        from {{ source('deputados', 'deputados__historico') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    deputado_id
                    , datahora
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_historico as (
        select
            cast(id as bigint) as id_deputado_registro
            , cast(uri as varchar) as uri
            , cast(nome as varchar) as nome
            , cast(nomeeleitoral as varchar) as nome_eleitoral
            , cast(siglapartido as varchar) as sigla_partido
            , cast(siglauf as varchar) as sigla_uf
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(urlfoto as varchar) as url_foto
            , cast(email as varchar) as email
            , try(cast(from_iso8601_timestamp(datahora) as timestamp)) as data_hora
            , cast(situacao as varchar) as situacao
            , cast(condicaoeleitoral as varchar) as condicao_eleitoral
            , cast(descricaostatus as varchar) as descricao_status
            , cast(deputado_id as bigint) as id_deputado
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_historico
