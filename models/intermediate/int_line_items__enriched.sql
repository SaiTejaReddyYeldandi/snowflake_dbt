-- Intermediate models are where joins and business logic happen. They are the
-- "working area" between clean staging models and the final marts. We keep them
-- as views so you can query them directly while debugging.
--
-- Here we take each order line and enrich it with: the product it sold, the
-- supplier who fulfilled it, the revenue it generated, and how well it was
-- delivered (fulfilment metrics). The net_amount() macro keeps the revenue
-- formula in one place.

with line_items as (
    select * from {{ ref('stg_tpch__line_items') }}
),
parts as (
    select * from {{ ref('stg_tpch__parts') }}
),
suppliers as (
    select * from {{ ref('stg_tpch__suppliers') }}
),
final as (
    select
        li.line_item_id,
        li.order_id,
        li.part_id,
        li.supplier_id,
        li.line_number,
        li.quantity,
        li.extended_price,
        li.discount_rate,
        li.tax_rate,

        -- Revenue measures (macro-driven so the definition is governed)
        {{ net_amount('li.extended_price', 'li.discount_rate') }}                as net_revenue,
        {{ net_amount('li.extended_price', 'li.discount_rate') }} * (1 + li.tax_rate) as gross_charge,
        li.extended_price * li.discount_rate                                     as discount_amount,

        -- Fulfilment / delivery performance measures
        li.ship_date,
        li.commit_date,
        li.receipt_date,
        datediff(day, li.ship_date, li.receipt_date)   as days_ship_to_receipt,
        datediff(day, li.commit_date, li.receipt_date) as days_late_vs_commit,
        (li.receipt_date > li.commit_date)             as is_late_delivery,

        li.return_flag,
        li.line_status,
        li.ship_mode,

        -- Product attributes pulled in from the part dimension
        p.part_name,
        p.brand,
        p.manufacturer,
        p.part_type,

        -- Supplier geography (their nation), kept separate from customer geography
        s.supplier_name,
        s.nation_id as supplier_nation_id

    from line_items li
    left join parts     p on li.part_id     = p.part_id
    left join suppliers s on li.supplier_id = s.supplier_id
)
select * from final
