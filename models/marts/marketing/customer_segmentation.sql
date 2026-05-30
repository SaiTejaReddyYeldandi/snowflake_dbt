-- RFM-style customer segmentation: a genuine analytical model, not just an
-- aggregation. We score every customer on Recency, Frequency and Monetary value
-- using NTILE (quintiles), then map score combinations to human-readable
-- segments marketing can act on. This shows "advanced data analysis" and
-- "storytelling with data" from the job spec.
with customers as (
    select * from {{ ref('dim_customers') }}
),
order_summary as (
    select
        customer_id,
        max(order_date)          as last_order_date,
        count(distinct order_id) as order_count,
        sum(order_net_revenue)   as lifetime_revenue
    from {{ ref('fct_orders') }}
    group by 1
),
as_of as (
    select max(order_date) as as_of_date from {{ ref('fct_orders') }}
),
rfm as (
    select
        c.customer_id,
        c.customer_name,
        c.market_segment,
        c.region_name,
        datediff(day, o.last_order_date, a.as_of_date) as recency_days,
        o.order_count                                  as frequency,
        o.lifetime_revenue                             as monetary
    from customers c
    inner join order_summary o on c.customer_id = o.customer_id
    cross join as_of a
),
scored as (
    select
        *,
        -- smaller recency_days = more recent = better, so order DESC then NTILE
        ntile(5) over (order by recency_days desc) as r_score,
        ntile(5) over (order by frequency asc)     as f_score,
        ntile(5) over (order by monetary asc)      as m_score
    from rfm
)
select
    *,
    case
        when r_score >= 4 and f_score >= 4 and m_score >= 4 then 'Champions'
        when r_score >= 3 and f_score >= 3                  then 'Loyal'
        when r_score >= 4 and f_score <= 2                  then 'New / Promising'
        when r_score <= 2 and f_score >= 3                  then 'At Risk'
        else 'Needs Attention'
    end as customer_segment
from scored
