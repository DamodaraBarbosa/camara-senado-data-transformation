with
    source as (
        select *
        from {{ source('grupos', 'grupos__historico') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by
                    idgrupo
                    , idlegislatura
                    , datastatus
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__grupos_historico as (
        select
            try_cast(idlegislatura as bigint) as id_legislatura
            , try(cast(from_iso8601_timestamp(datastatus) as date)) as data_status
            , cast(documentosgm as varchar) as documento_sgm
            , cast(oficiotitulo as varchar) as oficio_titulo
            , cast(oficioautortipo as varchar) as oficio_autor_tipo
            , cast(oficioautor as varchar) as oficio_autor
            , cast(oficioautoruri as varchar) as oficio_autor_uri
            , try(cast(from_iso8601_timestamp(oficiodataapresentacao) as date)) as oficio_data_apresentacao
            , try(cast(from_iso8601_timestamp(oficiodatapublicacao) as date)) as oficio_data_publicacao
            , cast(presidente as varchar) as presidente
            , cast(presidenteuri as varchar) as presidente_uri
            , cast(observacao as varchar) as observacao
            , cast(idgrupo as bigint) as id_grupo
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__grupos_historico
