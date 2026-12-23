{#
  Author: Damodara Barbosa
  Date: 2026-12-21

  Why source columns have data_type:
  The raw tables are external tables (JSON/NDJSON on S3) and Glue/Athena does
  not infer the schema on its own. This macro reads each column's name and
  data_type (models/camara/<group>/staging/<group>.yml) to generate the CREATE
  EXTERNAL TABLE statement; without an explicit type the DDL cannot be built and
  the macro fails. The types also pin the raw contract for the stg_* models,
  avoiding silent type changes.

  Why it only runs on prod:
  Every raw source points at the prod raw database, while the table location
  comes from the target bucket. On any other target the macro would drop the
  prod tables and recreate them over the wrong bucket.
#}
{% macro create_raw_tables(select=none, recreate=true) %}
  {% if execute %}
    {% if target.name != 'prod' %}
      {{ exceptions.raise_compiler_error('create_raw_tables só pode rodar com target prod (target atual: ' ~ target.name ~ ')') }}
    {% endif %}
    {% set ns = namespace(count=0) %}
    {% for src in graph.sources.values() if src.schema.endswith('-db-raw') %}
      {% if select is none or src.name == select %}
        {% if not src.columns %}
          {{ exceptions.raise_compiler_error('Source sem colunas: ' ~ src.name) }}
        {% endif %}

        {% set parts = src.name.split('__') %}
        {% set location = 's3://' ~ raw_bucket() ~ '/raw/' ~ parts[0] ~ '/' ~ parts[1] ~ '/' %}
        {% set relation = '`' ~ src.schema ~ '`.`' ~ src.identifier ~ '`' %}

        {% set cols = [] %}
        {% for col in src.columns.values() %}
          {% if not col.data_type %}
            {{ exceptions.raise_compiler_error(src.name ~ '.' ~ col.name ~ ' sem data_type') }}
          {% endif %}
          {% do cols.append('`' ~ col.name ~ '` ' ~ col.data_type) %}
        {% endfor %}

        {% if recreate %}
          {% do run_query('DROP TABLE IF EXISTS ' ~ relation) %}
        {% endif %}

        {% set is_text = (src.meta or {}).get('format') == 'text' %}
        {% set ddl %}
CREATE EXTERNAL TABLE IF NOT EXISTS {{ relation }} (
  {{ cols | join(',\n  ') }}
)
PARTITIONED BY (`ingestion_date` string)
{% if is_text %}ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'{% else %}ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'{% endif %}
LOCATION '{{ location }}'
TBLPROPERTIES (
  'projection.enabled'='true',
  'projection.ingestion_date.type'='date',
  'projection.ingestion_date.format'='yyyy-MM-dd',
  'projection.ingestion_date.range'='{{ var("raw_start_date") }},NOW',
  'storage.location.template'='{{ location }}ingestion_date=${ingestion_date}/'
)
        {% endset %}

        {% do run_query(ddl) %}
        {% do log('tabela raw aplicada: ' ~ src.name, info=true) %}
        {% set ns.count = ns.count + 1 %}
      {% endif %}
    {% endfor %}
    {% if ns.count == 0 %}
      {{ exceptions.raise_compiler_error('Nenhuma source raw selecionada') }}
    {% endif %}
  {% endif %}
{% endmacro %}
