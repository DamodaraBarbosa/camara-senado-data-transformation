with
    stg_camara__deputados_despesas as (
        select *
        from {{ ref("stg_camara__deputados_despesas") }}
    )

    , int_camara__comum_calendario as (
        select *
        from {{ ref("int_camara__comum_calendario") }}
    )

    , int_camara__deputados_deputados as (
        select *
        from {{ ref("int_camara__deputados_deputados") }}
    )

    , int_camara__partidos_partidos as (
        select *
        from {{ ref("int_camara__partidos_partidos") }}
    )

    , int_camara__comum_ufs as (
        select *
        from {{ ref("int_camara__comum_ufs") }}
    )

    , int_camara__legislaturas_legislaturas as (
        select *
        from {{ ref("int_camara__legislaturas_legislaturas") }}
    )

    , int_camara__despesas_tipos_despesa as (
        select *
        from {{ ref("int_camara__despesas_tipos_despesa") }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    The source has no unique key and some expenses come in identical rows, which are all real:
    the row number keeps each one with its own key
    */
    , expenses as (
        select
            *
            , row_number() over (
                partition by
                    id_deputado
                    , nome_parlamentar
                    , ano
                    , mes
                    , cod_sub_cota
                    , cod_documento
                    , num_documento
                    , parcela
                    , data_documento
                    , valor_documento
                order by
                    valor_glosa
                    , abs(valor_liquido)
                    , cnpj_cpf_fornecedor
                    , url_documento
            ) as row_num
        from stg_camara__deputados_despesas
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-28
    Since the ingestion of 2026-12-24 the Chamber publishes most net amounts with the sign
    inverted. The document amount keeps the right sign, negative only for reversals.
    Types 40 (housing allowance complement) and 996 (official mission air ticket) are the
    exception: their net amount was already the opposite of the document amount before that
    */
    , int_camara__despesas_despesas as (
        select
            {{ dbt_utils.generate_surrogate_key(["expenses.id_deputado", "expenses.nome_parlamentar", "expenses.ano", "expenses.mes", "expenses.cod_sub_cota", "expenses.cod_documento", "expenses.num_documento", "expenses.parcela", "expenses.data_documento", "expenses.valor_documento", "expenses.row_num"]) }} as sk_despesa
            , calendario.sk_data
            , expenses.data_documento
            , deputados.sk_deputado
            , expenses.id_deputado
            , partidos.sk_partido
            , partidos.id_partido
            , expenses.sigla_partido
            , ufs.sk_uf
            , expenses.sigla_uf
            , legislaturas.sk_legislatura
            , expenses.id_legislatura
            , tipos.sk_tipo_despesa
            , expenses.cod_sub_cota
            , expenses.ano
            , expenses.mes
            , expenses.cod_documento
            , expenses.cnpj_cpf_fornecedor
            , cast(expenses.valor_documento as decimal(18, 2)) as valor_documento
            , cast(expenses.valor_glosa as decimal(18, 2)) as valor_glosa
            , cast(
                case
                    when expenses.valor_documento < 0 then -abs(expenses.valor_liquido)
                    else abs(expenses.valor_liquido)
                end * if(expenses.cod_sub_cota in (40, 996), -1, 1) as decimal(18, 2)
            ) as valor_liquido
            , cast(expenses.valor_liquido as decimal(18, 2)) as valor_liquido_fonte
            , expenses.ingestion_date
        from expenses
        left join int_camara__comum_calendario as calendario
            on expenses.data_documento = calendario.data
        left join int_camara__deputados_deputados as deputados
            on expenses.id_deputado = deputados.id_deputado
        left join int_camara__partidos_partidos as partidos
            on expenses.sigla_partido = partidos.sigla
        left join int_camara__comum_ufs as ufs
            on expenses.sigla_uf = ufs.sigla_uf
        left join int_camara__legislaturas_legislaturas as legislaturas
            on expenses.id_legislatura = legislaturas.id_legislatura
        left join int_camara__despesas_tipos_despesa as tipos
            on expenses.cod_sub_cota = tipos.cod_sub_cota
    )

select *
from int_camara__despesas_despesas
