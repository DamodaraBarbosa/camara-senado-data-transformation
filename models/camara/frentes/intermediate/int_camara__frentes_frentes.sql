with
    stg_camara__frentes_ids as (
        select *
        from {{ ref("stg_camara__frentes_ids") }}
    )

    , seed_temas_frentes as (
        select *
        from {{ ref("seed_temas_frentes") }}
    )

    , titles as (
        select
            *
            , regexp_replace(normalize(lower(titulo), NFD), '\p{M}', '') as titulo_normalizado
        from stg_camara__frentes_ids
    )

    , themes as (
        select
            titles.id_frente
            , min_by(seed_temas_frentes.tema, seed_temas_frentes.prioridade) as tema
        from titles
        inner join seed_temas_frentes
            on regexp_like(titles.titulo_normalizado, '\b' || seed_temas_frentes.palavra)
        group by titles.id_frente
    )

    , int_camara__frentes_frentes as (
        select
            {{ dbt_utils.generate_surrogate_key(["titles.id_frente"]) }} as sk_frente
            , titles.id_frente
            , titles.titulo
            , cast(coalesce(themes.tema, 'Outros') as varchar) as tema
            , cast(regexp_like(titles.titulo_normalizado, '\bmista\b') as boolean) as mista
            , titles.ingestion_date
        from titles
        left join themes
            on titles.id_frente = themes.id_frente
    )

select *
from int_camara__frentes_frentes
