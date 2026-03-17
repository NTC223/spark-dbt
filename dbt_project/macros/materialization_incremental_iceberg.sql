{% materialization incremental_iceberg, adapter='spark' %}
  {%- set unique_key = config.get('unique_key') -%}
  {%- set incremental_predicate = config.get('incremental_predicate') -%}

  {%- set target_relation = this -%}
  {%- set existing_relation = load_relation(this) -%}

  {{ run_hooks(pre_hooks) }}

  {% if should_full_refresh() %}
    {{ log("Full Refresh: Drop table" ~ existing_relation, info=True) }}

    {% call statement('drop existing table') %}
      DROP TABLE IF EXISTS {{ target_relation }}
    {% endcall %}

    {% set existing_relation = none %}
  {% endif %}

  {%- if existing_relation is none -%}
    {# First run - full load #}
    {% call statement('main') %}
      CREATE TABLE {{ target_relation }}
      USING iceberg
      AS {{ sql }}
    {% endcall %}
  {%- else -%}
    {# Incremental run - only new data #}
    {% call statement('main') %}
      INSERT INTO {{ target_relation }}
      {{ sql }}
    {% endcall %}
  {%- endif -%}

  {{ run_hooks(post_hooks) }}

  {{ return({'relations': [target_relation]}) }}
{% endmaterialization %}
