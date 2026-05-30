-- Files in analyses/ are compiled by `dbt compile` (refs resolved) but never
-- materialised. Great for exploratory / ad-hoc queries you want versioned but
-- not built as tables. Grab the compiled SQL from target/compiled/... and run
-- it in Snowsight.
select
    customer_id,
    customer_name,
    region_name,
    sum(net_revenue) as lifetime_net_revenue,
    count(distinct order_id) as order_count
from {{ ref('fct_line_items') }}
group by 1, 2, 3
order by lifetime_net_revenue desc
limit 25
