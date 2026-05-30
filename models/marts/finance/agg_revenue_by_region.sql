-- Revenue by region vs target. Demonstrates joining warehouse data to a
-- business-maintained seed (region_targets) and computing an attainment KPI.
with revenue as (
    select
        region_name,
        sum(net_revenue)         as total_net_revenue,
        count(distinct order_id) as order_count,
        count(distinct customer_id) as customer_count
    from {{ ref('fct_line_items') }}
    group by 1
),
targets as (
    select * from {{ ref('region_targets') }}
)
select
    revenue.region_name,
    revenue.total_net_revenue,
    revenue.order_count,
    revenue.customer_count,
    targets.sales_target_usd,
    round(revenue.total_net_revenue / nullif(targets.sales_target_usd, 0) * 100, 1)
        as target_attainment_pct
from revenue
left join targets
    on upper(revenue.region_name) = upper(targets.region_name)
