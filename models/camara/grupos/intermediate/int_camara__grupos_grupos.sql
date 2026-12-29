with
    stg_camara__grupos_ids as (
        select *
        from {{ ref("stg_camara__grupos_ids") }}
    )

    , seed_grupos as (
        select *
        from {{ ref("seed_grupos") }}
    )

    , int_camara__grupos_grupos as (
        select
            {{ dbt_utils.generate_surrogate_key(["grupos.id_grupo"]) }} as sk_grupo
            , grupos.id_grupo
            , grupos.nome
            , cast(coalesce(seed_grupos.pais_bloco, grupos.nome) as varchar) as pais_bloco
            , cast(seed_grupos.regiao as varchar) as regiao
            , cast(seed_grupos.tipo as varchar) as tipo
            , cast(grupos.ano_criacao / 10 * 10 as varchar) as decada_criacao
            , cast(grupos.ativo = '1' as boolean) as ativo
            , grupos.ingestion_date
        from stg_camara__grupos_ids as grupos
        left join seed_grupos
            on grupos.id_grupo = seed_grupos.id_grupo
    )

select *
from int_camara__grupos_grupos
