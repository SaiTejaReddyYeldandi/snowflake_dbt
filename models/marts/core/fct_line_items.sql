-- ============================================================================
-- fct_line_items  -  the grain (lowest-level) fact table of the warehouse.
-- One row per order line, carrying every measure plus the dimension keys and
-- the descriptive context (customer, geography, order date) analysts need.
--
-- MATERIALISED INCREMENTALLY: instead of rebuilding all ~6M rows every run,
-- after the first build dbt only processes orders newer than what is already
-- loaded. This is the pattern behind efficient, automated pipelines (a key job
-- requirement). On a static dataset like TPC-H you demonstrate it by running
-- once, then again (0 new rows), then `dbt run --full-refresh` to rebuild.
-- ============================================================================
{{
    config(
        materialized='incremental',
        unique_key='line_item_id',
        incremental_strategy='merge',
        on_schema_change='append_new_columns'
    )
}}

with line_items as (
    select * from {{ ref('int_line_items__enriched') }}
),
orders as (
    select * from {{ ref('int_orders__enriched') }}
),
final as (
    select
        li.line_item_id,
        li.order_id,
        li.part_id,
        li.supplier_id,

        -- order/customer context (denormalised onto the fact for easy BI slicing)
        o.order_date,
        o.order_status,
        o.customer_id,
        o.customer_name,
        o.market_segment,
        o.nation_name,
        o.region_name,

        -- measures
        li.quantity,
        li.extended_price,
        li.discount_rate,
        li.net_revenue,
        li.gross_charge,
        li.discount_amount,

        -- fulfilment
        li.ship_date,
        li.receipt_date,
        li.days_ship_to_receipt,
        li.days_late_vs_commit,
        li.is_late_delivery,
        li.return_flag,
        li.ship_mode,

        -- product context
        li.part_name,
        li.brand,
        li.part_type
    from line_items li
    inner join orders o on li.order_id = o.order_id
)

select * from final

{% if is_incremental() %}
  -- Only pull rows newer than the latest order_date already in the table.
  where order_date > (select max(order_date) from {{ this }})
{% endif %}
