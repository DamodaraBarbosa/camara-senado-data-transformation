/*
Author: Damodara Barbosa
Date: 2026-12-24
Raw holds one almost complete snapshot per week and every target reads the prod raw, so
outside prod only the recent partitions are read. Use --vars '{raw_sample_days: 0}' to read
the whole history. The filter goes in the query (not in a subquery around source) so that
"$path" and "$file_modified_time" stay available
*/
{% macro raw_sample_filter(keyword='where') -%}
  {%- set days = var('raw_sample_days') | int -%}
  {%- if target.name != 'prod' and days > 0 -%}
    {{ keyword }} ingestion_date >= date_format(current_date - interval '{{ days }}' day, '%Y-%m-%d')
  {%- endif -%}
{%- endmacro %}
