with
    source as (
        select *
        from {{ source('partidos', 'partidos__ids') }}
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

    , stg_camara__partidos_ids as (
        select
            cast(id as bigint) as id_partido
            , cast(sigla as varchar) as sigla
            , cast(nome as varchar) as nome
            , cast(uri as varchar) as uri
            , try(cast(from_iso8601_timestamp(status.data) as timestamp)) as status_data_hora
            , try_cast(status.idlegislatura as bigint) as id_legislatura_status
            , cast(status.situacao as varchar) as status_situacao
            , try_cast(status.totalposse as bigint) as status_total_posse
            , try_cast(status.totalmembros as bigint) as status_total_membros
            , cast(status.urimembros as varchar) as status_uri_membros
            , cast(status.lider.uri as varchar) as lider_uri
            , cast(status.lider.nome as varchar) as lider_nome
            , cast(status.lider.siglapartido as varchar) as lider_sigla_partido
            , cast(status.lider.uripartido as varchar) as lider_uri_partido
            , cast(status.lider.uf as varchar) as lider_uf
            , cast(status.lider.idlegislatura as bigint) as id_legislatura_lider
            , cast(status.lider.urlfoto as varchar) as lider_url_foto
            , cast(numeroeleitoral as varchar) as numero_eleitoral
            , cast(urllogo as varchar) as url_logo
            , cast(urlwebsite as varchar) as url_website
            , cast(urlfacebook as varchar) as url_facebook
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__partidos_ids
