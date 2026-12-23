with
    -- Um arquivo de 2026-08-30 traz o registro inteiro aninhado em id, o que quebra a leitura da coluna
    -- como bigint. Por isso id (igual a idgrupo) não é lido e as linhas sem idgrupo são descartadas
    source as (
        select
            nome
            , membros
            , idgrupo
            , ingestion_date
        from {{ source('grupos', 'grupos__membros') }}
        where idgrupo is not null
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by idgrupo
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__grupos_membros as (
        select
            cast(nome as varchar) as nome
            , cast(membros as varchar) as membros
            , cast(idgrupo as bigint) as id_grupo
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__grupos_membros

