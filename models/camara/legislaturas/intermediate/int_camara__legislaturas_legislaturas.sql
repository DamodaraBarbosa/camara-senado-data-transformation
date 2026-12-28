with
    stg_camara__legislaturas_ids as (
        select *
        from {{ ref("stg_camara__legislaturas_ids") }}
    )

    , latest as (
        select
            max(id_legislatura) as id_legislatura
            , max(ingestion_date) as ingestion_date
        from stg_camara__legislaturas_ids
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Raw only has the current legislature, but expenses and fronts point to older ones. They last
    four years, from February to January, and the 49th started in 1991
    */
    , legislatures as (
        select
            generated.numero as id_legislatura
            , date_add('year', 4 * (generated.numero - 49), date '1991-02-01') as data_inicio
            , date_add('year', 4 * (generated.numero - 49), date '1995-01-31') as data_fim
            , latest.ingestion_date
        from latest
        cross join unnest(sequence(49, latest.id_legislatura)) as generated (numero)
    )

    , int_camara__legislaturas_legislaturas as (
        select
            {{ dbt_utils.generate_surrogate_key(["legislatures.id_legislatura"]) }} as sk_legislatura
            , cast(legislatures.id_legislatura as bigint) as id_legislatura
            , cast(coalesce(source.data_inicio, legislatures.data_inicio) as date) as data_inicio
            , cast(coalesce(source.data_fim, legislatures.data_fim) as date) as data_fim
            , legislatures.ingestion_date
        from legislatures
        left join stg_camara__legislaturas_ids as source
            on legislatures.id_legislatura = source.id_legislatura
    )

select *
from int_camara__legislaturas_legislaturas
