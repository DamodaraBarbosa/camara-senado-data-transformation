with
    stg_camara__partidos_ids as (
        select *
        from {{ ref("stg_camara__partidos_ids") }}
    )

    , partidos_with_sk as (
        select
            {{ dbt_utils.generate_surrogate_key(["id_partido"]) }} as sk_partido
            , id_partido
            , sigla
            , nome
            , uri
            , status_data_hora
            , id_legislatura_status
            , status_situacao
            , status_total_posse
            , status_total_membros
            , status_uri_membros
            , lider_uri
            , lider_nome
            , lider_sigla_partido
            , lider_uri_partido
            , lider_uf
            , id_legislatura_lider
            , lider_url_foto
            , numero_eleitoral
            , url_logo
            , url_website
            , url_facebook
            , ingestion_date
        from stg_camara__partidos_ids
    )

    , int_camara__partidos_partidos as (
        select
            sk_partido
            , id_partido
            , sigla
            , nome
            , id_legislatura_status
            , status_situacao
            , lider_nome
            , lider_url_foto
            , url_logo
            , ingestion_date
        from partidos_with_sk
    )

select *
from int_camara__partidos_partidos
