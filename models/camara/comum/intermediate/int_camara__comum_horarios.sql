with
    stg_camara__eventos_ids as (
        select *
        from {{ ref("stg_camara__eventos_ids") }}
    )

    , latest as (
        select max(ingestion_date) as ingestion_date
        from stg_camara__eventos_ids
    )

    , minutes as (
        select
            date_format(date_add('minute', minuto, timestamp '1991-01-01 00:00:00'), '%H:%i') as hora
            , minuto / 60 as hora_do_dia
        from unnest(sequence(0, 1439)) as generated (minuto)
    )

    , int_camara__comum_horarios as (
        select
            {{ dbt_utils.generate_surrogate_key(["minutes.hora"]) }} as sk_horario
            , cast(minutes.hora as varchar) as hora
            , cast(case
                when minutes.hora_do_dia between 5 and 11 then 'Manhã'
                when minutes.hora_do_dia between 12 and 17 then 'Tarde'
                else 'Noite'
            end as varchar) as turno
            , latest.ingestion_date
        from minutes
        cross join latest
    )

select *
from int_camara__comum_horarios
