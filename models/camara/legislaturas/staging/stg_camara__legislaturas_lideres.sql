with
    source as (
        select *
        from {{ source('legislaturas', 'legislaturas__lideres') }}
        {{ raw_sample_filter() }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    The same key may come with different end dates: prefer the open record and then the latest end date
    */
    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    parlamentar.id
                    , idlegislatura
                    , bancada.nome
                    , titulo
                    , datainicio
                order by
                    ingestion_date desc
                    , datafim desc nulls first
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__legislaturas_lideres as (
        select
            cast(parlamentar.id as bigint) as id_deputado
            , cast(parlamentar.uri as varchar) as parlamentar_uri
            , cast(parlamentar.nome as varchar) as parlamentar_nome
            , cast(parlamentar.siglapartido as varchar) as parlamentar_sigla_partido
            , cast(parlamentar.uripartido as varchar) as parlamentar_uri_partido
            , cast(parlamentar.siglauf as varchar) as parlamentar_sigla_uf
            , cast(parlamentar.idlegislatura as bigint) as id_legislatura_parlamentar
            , cast(parlamentar.email as varchar) as parlamentar_email
            , cast(parlamentar.urlfoto as varchar) as parlamentar_url_foto
            , cast(titulo as varchar) as titulo
            , cast(bancada.tipo as varchar) as bancada_tipo
            , cast(bancada.nome as varchar) as bancada_nome
            , cast(bancada.uri as varchar) as bancada_uri
            , try(cast(datainicio as date)) as data_inicio
            , try(cast(datafim as date)) as data_fim
            , cast(idlegislatura as bigint) as id_legislatura
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__legislaturas_lideres
