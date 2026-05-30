with source as (
    select * from {{ source('tpch', 'lineitem') }}
),
renamed as (
    select
        -- TPC-H line items have no single-column key, so we build a surrogate
        -- key from (order, line number) using dbt_utils. Surrogate keys give
        -- every grain a stable single-column id to test uniqueness against.
        {{ dbt_utils.generate_surrogate_key(['l_orderkey', 'l_linenumber']) }} as line_item_id,
        l_orderkey     as order_id,
        l_partkey      as part_id,
        l_suppkey      as supplier_id,
        l_linenumber   as line_number,
        l_quantity     as quantity,
        l_extendedprice as extended_price,
        l_discount     as discount_rate,
        l_tax          as tax_rate,
        l_returnflag   as return_flag,
        l_linestatus   as line_status,
        l_shipdate     as ship_date,
        l_commitdate   as commit_date,
        l_receiptdate  as receipt_date,
        l_shipmode     as ship_mode,
        l_shipinstruct as ship_instruction
    from source
)
select * from renamed
