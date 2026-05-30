-- Staging = one model per source table. Job: select, rename to a consistent
-- snake_case convention, light type work. NO joins, NO business logic here.
with source as (
    select * from {{ source('tpch', 'customer') }}
),
renamed as (
    select
        c_custkey     as customer_id,
        c_name        as customer_name,
        c_address     as address,
        c_nationkey   as nation_id,
        c_phone       as phone_number,
        c_acctbal     as account_balance,
        c_mktsegment  as market_segment
    from source
)
select * from renamed
