with
    int_camara__despesas_despesas as (
        select *
        from {{ ref("int_camara__despesas_despesas") }}
    )

    , fact_despesas as (
        select
            sk_despesa
            , sk_data
            , data_documento
            , sk_deputado
            , id_deputado
            , sk_partido
            , id_partido
            , sigla_partido
            , sk_uf
            , sigla_uf
            , sk_legislatura
            , id_legislatura
            , sk_tipo_despesa
            , cod_sub_cota
            , ano
            , mes
            , cod_documento
            , cnpj_cpf_fornecedor
            , valor_documento
            , valor_glosa
            , valor_liquido
            , valor_liquido_fonte
            , ingestion_date
        from int_camara__despesas_despesas
    )

select *
from fact_despesas
