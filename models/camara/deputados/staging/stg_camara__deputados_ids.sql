with
    source as (
        select *
        from {{ source('deputados', 'deputados__ids') }}
        {{ raw_sample_filter() }}
    )

    , ranked_source as (
        select
            *
            , row_number() over (
                partition by id
                order by ingestion_date desc
            ) as row_num
        from source
    )

    , dedup_source as (
        select *
        from ranked_source
        where row_num = 1
    )

    , stg_camara__deputados_ids as (
        select
            cast(id as bigint) as id_deputado
            , cast(uri as varchar) as uri
            , cast(nomecivil as varchar) as nome_civil
            , cast(ultimostatus.id as bigint) as id_deputado_ultimo_status
            , cast(ultimostatus.uri as varchar) as ultimo_status_uri
            , cast(ultimostatus.nome as varchar) as ultimo_status_nome
            , cast(ultimostatus.siglapartido as varchar) as ultimo_status_sigla_partido
            , cast(ultimostatus.uripartido as varchar) as ultimo_status_uri_partido
            , cast(ultimostatus.siglauf as varchar) as ultimo_status_sigla_uf
            , cast(ultimostatus.idlegislatura as bigint) as id_legislatura_ultimo_status
            , cast(ultimostatus.urlfoto as varchar) as ultimo_status_url_foto
            , cast(ultimostatus.email as varchar) as ultimo_status_email
            , try(cast(ultimostatus.data as date)) as ultimo_status_data
            , cast(ultimostatus.nomeeleitoral as varchar) as ultimo_status_nome_eleitoral
            , cast(ultimostatus.gabinete.nome as varchar) as gabinete_nome
            , cast(ultimostatus.gabinete.predio as varchar) as gabinete_predio
            , cast(ultimostatus.gabinete.sala as varchar) as gabinete_sala
            , cast(ultimostatus.gabinete.andar as varchar) as gabinete_andar
            , cast(ultimostatus.gabinete.telefone as varchar) as gabinete_telefone
            , cast(ultimostatus.gabinete.email as varchar) as gabinete_email
            , cast(ultimostatus.situacao as varchar) as ultimo_status_situacao
            , cast(ultimostatus.condicaoeleitoral as varchar) as ultimo_status_condicao_eleitoral
            , cast(ultimostatus.descricaostatus as varchar) as ultimo_status_descricao_status
            , cast(cpf as varchar) as cpf
            , cast(sexo as varchar) as sexo
            , cast(urlwebsite as varchar) as url_website
            , cast(redesocial as varchar) as rede_social
            , try(cast(datanascimento as date)) as data_nascimento
            , try(cast(datafalecimento as date)) as data_falecimento
            , cast(ufnascimento as varchar) as uf_nascimento
            , cast(municipionascimento as varchar) as municipio_nascimento
            , cast(escolaridade as varchar) as escolaridade
            , ingestion_date
        from dedup_source
    )

select *
from stg_camara__deputados_ids
