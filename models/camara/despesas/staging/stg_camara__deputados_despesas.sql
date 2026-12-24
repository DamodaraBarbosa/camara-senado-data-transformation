with
    source as (
        select
            *
            , "$path" as file_path
            , "$file_modified_time" as file_modified_at
        from {{ source('despesas', 'deputados__despesas') }}
        {{ raw_sample_filter() }}
    )

    /*
    Author: Damodara Barbosa
    Date: 2026-12-24
    There is no stable key (reversals repeat the document): each file brings full years, so each
    year/legislature comes from the latest file that contains it. The legislature is part of the
    grain because a turnover year has two of them (January belongs to the previous one).
    Window functions instead of a join so the raw is read only once
    */
    , keyed_source as (
        select
            *
            , max(ingestion_date) over (
                partition by
                    ano
                    , codlegislatura
                    , file_path
            ) as file_ingestion_date
            , max(file_modified_at) over (
                partition by
                    ano
                    , codlegislatura
                    , file_path
            ) as file_last_modified_at
        from source
        where ano is not null
            and codlegislatura is not null
    )

    , ranked_source as (
        select
            *
            , dense_rank() over (
                partition by
                    ano
                    , codlegislatura
                order by
                    file_ingestion_date desc
                    , file_last_modified_at desc
                    , file_path
            ) as file_rank
        from keyed_source
    )

    , dedup_source as (
        select *
        from ranked_source
        where file_rank = 1
    )

    , stg_camara__deputados_despesas as (
        select
            cast(deputadoid as bigint) as id_deputado
            , cast(nomeparlamentar as varchar) as nome_parlamentar
            , cast(ano as bigint) as ano
            , cast(mes as bigint) as mes
            , cast(tipodespesa as varchar) as tipo_despesa
            , cast(coddocumento as bigint) as cod_documento
            , cast(tipodocumento as varchar) as tipo_documento
            , cast(codtipodocumento as bigint) as cod_tipo_documento
            , try(cast(from_iso8601_timestamp(datadocumento) as date)) as data_documento
            , cast(numdocumento as varchar) as num_documento
            , cast(valordocumento as double) as valor_documento
            , cast(valorglosa as double) as valor_glosa
            , cast(valorliquido as double) as valor_liquido
            , cast(nomefornecedor as varchar) as nome_fornecedor
            , cast(cnpjcpffornecedor as varchar) as cnpj_cpf_fornecedor
            , cast(cnpjcpffornecedorformatado as varchar) as cnpj_cpf_fornecedor_formatado
            , cast(codlote as bigint) as cod_lote
            , cast(parcela as bigint) as parcela
            , cast(urldocumento as varchar) as url_documento
            , cast(codsubcota as bigint) as cod_sub_cota
            , cast(codespecificacaosubcota as bigint) as cod_especificacao_sub_cota
            , cast(siglauf as varchar) as sigla_uf
            , cast(siglapartido as varchar) as sigla_partido
            , cast(idlegislatura as bigint) as ano_inicio_legislatura
            , cast(codlegislatura as bigint) as id_legislatura
            , cast(passageiro as varchar) as passageiro
            , cast(trecho as varchar) as trecho
            , cast(numressarcimento as varchar) as num_ressarcimento
            , try(cast(from_iso8601_timestamp(datapagamentorestituicao) as date)) as data_pagamento_restituicao
            , cast(valorrestituicao as double) as valor_restituicao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_despesas
