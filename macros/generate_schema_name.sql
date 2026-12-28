/*
Author: Damodara Barbosa
Date: 2026-12-28
Each layer has its own database, named after the staging one (the target schema) with the
layer as suffix. The ci target keeps every layer in the pull request database, which is the
only one its role can write to and the one drop_ci_schema removes
*/
{% macro generate_schema_name(custom_schema_name, node) -%}
  {%- if custom_schema_name is none or target.name == 'ci' -%}
    {{ target.schema }}
  {%- else -%}
    {{ target.schema | replace('-staging', '-' ~ custom_schema_name | trim) }}
  {%- endif -%}
{%- endmacro %}
