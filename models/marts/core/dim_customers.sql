-- A clean customer dimension with geography flattened on. Dimensions answer
-- "who / what / where"; they hold descriptive attributes, not measures.
with customers as (
    select * from {{ ref('stg_tpch__customers') }}
),
nations as (
    select * from {{ ref('stg_tpch__nations') }}
),
regions as (
    select * from {{ ref('stg_tpch__regions') }}
)
select
    c.customer_id,
    c.customer_name,
    c.market_segment,
    c.account_balance,
    n.nation_name,
    r.region_name
from customers c
left join nations n on c.nation_id = n.nation_id
left join regions r on n.region_id = r.region_id
