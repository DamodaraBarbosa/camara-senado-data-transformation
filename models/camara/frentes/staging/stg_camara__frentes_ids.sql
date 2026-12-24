with
    source as (
        select *
        from {{ source('frentes', 'frentes__ids') }}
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

    , stg_camara__frentes_ids as (
        select
            cast(id as bigint) as id_frente
            , cast(uri as varchar) as uri
            , cast(titulo as varchar) as titulo
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(telefone as varchar) as telefone
            , cast(email as varchar) as email
            , cast(keywords as varchar) as keywords
            , cast(idsituacao as varchar) as id_situacao
            , cast(situacao as varchar) as situacao
            , cast(urlwebsite as varchar) as url_website
            , cast(urldocumento as varchar) as url_documento
            , cast(coordenador.id as bigint) as id_coordenador
            , cast(coordenador.uri as varchar) as coordenador_uri
            , cast(coordenador.nome as varchar) as coordenador_nome
            , cast(coordenador.siglapartido as varchar) as coordenador_sigla_partido
            , cast(coordenador.uripartido as varchar) as coordenador_uri_partido
            , cast(coordenador.siglauf as varchar) as coordenador_sigla_uf
            , cast(coordenador.idlegislatura as bigint) as id_legislatura_coordenador
            , cast(coordenador.urlfoto as varchar) as coordenador_url_foto
            , cast(coordenador.email as varchar) as coordenador_email
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__frentes_ids
