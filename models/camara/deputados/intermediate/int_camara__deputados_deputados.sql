with
    stg_camara__deputados_ids as (
        select *
        from {{ ref("stg_camara__deputados_ids") }}
    )

    , deputies as (
        select
            *
            , date_diff('year', data_nascimento, cast(ingestion_date as date)) as idade
        from stg_camara__deputados_ids
    )

    , int_camara__deputados_deputados as (
        select
            {{ dbt_utils.generate_surrogate_key(["id_deputado"]) }} as sk_deputado
            , id_deputado
            , ultimo_status_nome_eleitoral as nome_parlamentar
            , sexo
            , escolaridade
            , cast(
                case
                    when idade is null then null
                    when idade < 30 then 'Até 29'
                    when idade < 40 then '30 a 39'
                    when idade < 50 then '40 a 49'
                    when idade < 60 then '50 a 59'
                    when idade < 70 then '60 a 69'
                    else '70 ou mais'
                end as varchar
            ) as faixa_etaria
            , ultimo_status_situacao as situacao_atual
            , ultimo_status_url_foto as url_foto
            , ingestion_date
        from deputies
    )

select *
from int_camara__deputados_deputados
