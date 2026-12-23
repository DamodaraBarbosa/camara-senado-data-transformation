with
    source as (
        select
            *
            , "$path" as file_path
            , "$file_modified_time" as file_modified_at
        from {{ source('despesas', 'deputados__despesas') }}
    )

    -- Sem chave estável (estornos repetem o documento): cada arquivo é um snapshot completo,
    -- então vale apenas o mais recente
    , latest_file as (
        select file_path
        from source
        group by file_path
        order by max(ingestion_date) desc, max(file_modified_at) desc
        limit 1
    )

    , dedup_source as (
        select source.*
        from source
        inner join latest_file
            on source.file_path = latest_file.file_path
    )

    , stg_camara__deputados_despesas as (
        select
            cast(deputadoid as bigint) as deputado_id
            , cast(nomeparlamentar as varchar) as nome_parlamentar
            , cast(ano as bigint) as ano
            , cast(mes as bigint) as mes
            , cast(tipodespesa as varchar) as tipo_despesa
            , cast(coddocumento as bigint) as cod_documento
            , cast(tipodocumento as varchar) as tipo_documento
            , cast(codtipodocumento as bigint) as cod_tipo_documento
            , try(cast(from_iso8601_timestamp(datadocumento) as timestamp)) as data_documento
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
            , cast(idlegislatura as bigint) as id_legislatura
            , cast(codlegislatura as bigint) as cod_legislatura
            , cast(passageiro as varchar) as passageiro
            , cast(trecho as varchar) as trecho
            , cast(numressarcimento as varchar) as num_ressarcimento
            , try(cast(from_iso8601_timestamp(datapagamentorestituicao) as timestamp)) as data_pagamento_restituicao
            , cast(valorrestituicao as double) as valor_restituicao
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_despesas

