/*
Author: Damodara Barbosa
Date: 2026-12-24
Tables are dropped one by one through the adapter because it also deletes their
files on S3, which DROP DATABASE CASCADE would leave behind.
*/
{% macro drop_ci_schema() %}
  {% if execute %}
    {% if target.name != 'ci' or '-ci-pr-' not in target.schema %}
      {{ exceptions.raise_compiler_error('drop_ci_schema only runs on a ci schema (target: ' ~ target.name ~ ', schema: ' ~ target.schema ~ ')') }}
    {% endif %}
    {% set schema_relation = api.Relation.create(database=target.database, schema=target.schema) %}
    {% for relation in adapter.list_relations_without_caching(schema_relation) %}
      {% do adapter.drop_relation(relation) %}
      {% do log('table dropped: ' ~ relation.identifier, info=true) %}
    {% endfor %}
    {% do adapter.drop_schema(schema_relation) %}
    {% do log('schema dropped: ' ~ target.schema, info=true) %}
  {% endif %}
{% endmacro %}
