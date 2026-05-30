-- ============================================================================
-- fct_orders  -  order-grain fact, aggregated up from fct_line_items.
-- One row per order with rolled-up revenue and a fulfilment flag. Also
-- incremental so it stays cheap to refresh.
-- ============================================================================
{{
    config(
        materialized='incremental',
        unique_key='order_id',
        incremental_strategy='merge'
    )
}}

with line_items as (
    select * from {{ ref('fct_line_items') }}
),
aggregated as (
    select
        order_id,
        order_date,
        order_status,
        customer_id,
        customer_name,
        market_segment,
        nation_name,
        region_name,
        count(*)                                                  as line_item_count,
        sum(quantity)                                             as total_quantity,
        sum(net_revenue)                                          as order_net_revenue,
        sum(gross_charge)                                         as order_gross_charge,
        sum(discount_amount)                                      as order_discount_amount,
        boolor_agg(is_late_delivery)                              as has_late_delivery,
        sum(case when is_late_delivery then 1 else 0 end)         as late_line_count
    from line_items
    group by 1, 2, 3, 4, 5, 6, 7, 8
)

select * from aggregated

{% if is_incremental() %}
  where order_date > (select max(order_date) from {{ this }})
{% endif %}
