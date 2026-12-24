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
    Date: 2026-12-23
    There is no stable key (reversals repeat the document): each file brings full years, so each
    year/legislature comes from the latest file that contains it. The legislature is part of the
    grain because a turnover year has two of them (January belongs to the previous one)
    */
    , ranked_files as (
        select
            ano
            , codlegislatura
            , file_path
            , row_number() over (
                partition by
                    ano
                    , codlegislatura
                order by
                    max(ingestion_date) desc
                    , max(file_modified_at) desc
            ) as file_rank
        from source
        group by
            ano
            , codlegislatura
            , file_path
    )

    , dedup_source as (
        select source.*
        from source
        inner join ranked_files
            on source.file_path = ranked_files.file_path
            and source.ano = ranked_files.ano
            and source.codlegislatura = ranked_files.codlegislatura
        where ranked_files.file_rank = 1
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
