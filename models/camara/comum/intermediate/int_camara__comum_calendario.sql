with
    stg_camara__deputados_despesas as (
        select *
        from {{ ref("stg_camara__deputados_despesas") }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    The expense competence (ano, mes) tells the last month with data: data_documento has typos
    that go back to 2002
    */
    , last_month as (
        select
            max(ano * 100 + mes) % 100 as ultimo_mes
            , max(ingestion_date) as ingestion_date
        from stg_camara__deputados_despesas
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Athena limits sequence() to 10,000 items, so years and days are generated apart. The range
    starts with the 49th legislature and goes four years past the current one
    */
    , dates as (
        select cast(date_add('day', dia, date_add('year', ano - 1991, date '1991-01-01')) as date) as data
        from unnest(sequence(1991, cast(year(current_date) as integer) + 4)) as anos (ano)
        cross join unnest(sequence(0, 365)) as dias (dia)
        where year(date_add('day', dia, date_add('year', ano - 1991, date '1991-01-01'))) = ano
    )

    , int_camara__comum_calendario as (
        select
            {{ dbt_utils.generate_surrogate_key(["dates.data"]) }} as sk_data
            , dates.data
            , cast(year(dates.data) as integer) as ano
            , cast(month(dates.data) as integer) as mes
            , cast(element_at(array['Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'], month(dates.data)) as varchar) as nome_mes
            , cast(element_at(array['Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira', 'Sexta-feira', 'Sábado', 'Domingo'], day_of_week(dates.data)) as varchar) as dia_semana
            , cast(year(dates.data) % 2 = 0 as boolean) as ano_eleitoral
            , cast(month(dates.data) <= last_month.ultimo_mes as boolean) as periodo_comparavel
            , last_month.ingestion_date
        from dates
        cross join last_month
    )

select *
from int_camara__comum_calendario
