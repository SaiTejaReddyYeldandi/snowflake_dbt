-- Supplier dimension with nation/region attached.
with suppliers as (
    select * from {{ ref('stg_tpch__suppliers') }}
),
nations as (
    select * from {{ ref('stg_tpch__nations') }}
),
regions as (
    select * from {{ ref('stg_tpch__regions') }}
)
select
    s.supplier_id,
    s.supplier_name,
    s.account_balance,
    n.nation_name,
    r.region_name
from suppliers s
left join nations n on s.nation_id = n.nation_id
left join regions r on n.region_id = r.region_id
