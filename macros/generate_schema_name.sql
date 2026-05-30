{#
    Override dbt's default schema-naming behaviour.

    By default dbt prefixes the custom schema with your target schema, e.g. a
    model configured with +schema: marts while connected as schema 'dbt_dev'
    lands in 'DBT_DEV_MARTS'. For a single-developer analytics project that is
    noisy, and it makes the Power BI connection unpredictable.

    This version uses the custom schema name as-is (STAGING, MARTS, ...), and
    falls back to the connection's default schema when no custom schema is set.

    Trade-off worth knowing for the interview: the default behaviour exists to
    isolate developers from each other on a shared warehouse. On a team you would
    keep an environment prefix in prod. Here, solo, clean names win.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
