-- Enrich each order with the customer who placed it and that customer's
-- geography (nation -> region). This is the order-level "who and where" that we
-- later attach to every line item so analysts can slice revenue by region,
-- market segment, etc. without writing joins themselves.

with orders as (
    select * from {{ ref('stg_tpch__orders') }}
),
customers as (
    select * from {{ ref('stg_tpch__customers') }}
),
nations as (
    select * from {{ ref('stg_tpch__nations') }}
),
regions as (
    select * from {{ ref('stg_tpch__regions') }}
),
final as (
    select
        o.order_id,
        o.customer_id,
        o.order_status,
        o.order_date,
        o.order_priority,
        o.order_total_price,
        c.customer_name,
        c.market_segment,
        n.nation_name,
        r.region_name
    from orders o
    left join customers c on o.customer_id = c.customer_id
    left join nations   n on c.nation_id   = n.nation_id
    left join regions   r on n.region_id   = r.region_id
)
select * from final
