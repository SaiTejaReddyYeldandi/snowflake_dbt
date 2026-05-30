{#
    SCD Type 2 snapshot of suppliers.
    --------------------------------
    Source systems usually overwrite records in place, so history is lost. A
    snapshot captures changes over time: when a supplier's account_balance or
    name changes, dbt closes the old row (sets dbt_valid_to) and inserts a new
    one. This is how you preserve history in a warehouse, and a strong talking
    point for "data management" in the interview.

    Run with:  dbt snapshot
    The 'check' strategy compares the listed columns each run. (TPC-H is static,
    so to SEE a new version you can manually UPDATE a supplier row in Snowflake
    between two `dbt snapshot` runs.)
#}
{% snapshot suppliers_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='supplier_id',
        strategy='check',
        check_cols=['supplier_name', 'account_balance']
    )
}}

select
    supplier_id,
    supplier_name,
    account_balance,
    nation_id
from {{ ref('stg_tpch__suppliers') }}

{% endsnapshot %}
