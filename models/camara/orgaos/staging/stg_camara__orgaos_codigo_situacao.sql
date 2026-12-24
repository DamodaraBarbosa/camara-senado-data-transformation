with
    source as (
        select *
        from {{ source('orgaos', 'orgaos__codigo_situacao') }}
        {{ raw_sample_filter() }}
    )

    , parsed_source as (
        select
            try(json_parse(payload)) as payload_json
            , ingestion_date
        from source
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    Up to 2026-12-13 each file is a single JSON array; afterwards NDJSON (one object per line)
    */
    , unnested_source as (
        select
            json_extract_scalar(item, '$.cod') as cod
            , json_extract_scalar(item, '$.sigla') as sigla
            , json_extract_scalar(item, '$.nome') as nome
            , json_extract_scalar(item, '$.descricao') as descricao
            , ingestion_date
        from parsed_source
        cross join unnest(
            coalesce(try(cast(payload_json as array(json))), array[payload_json])
        ) as t (item)
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by cod
                order by ingestion_date desc
            ) as row_num
        from unnested_source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__orgaos_codigo_situacao as (
        select
            cast(cod as varchar) as cod
            , cast(sigla as varchar) as sigla
            , cast(nome as varchar) as nome
            , cast(descricao as varchar) as descricao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__orgaos_codigo_situacao
