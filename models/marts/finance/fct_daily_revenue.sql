-- Daily revenue KPI table. One row per day with the headline numbers a finance
-- dashboard needs. This is the kind of "recurring KPI" the job asks for.
select
    order_date,
    count(distinct order_id)                          as order_count,
    count(*)                                           as line_item_count,
    sum(quantity)                                      as units_sold,
    sum(net_revenue)                                   as net_revenue,
    sum(gross_charge)                                  as gross_charge,
    sum(discount_amount)                               as discount_amount,
    sum(net_revenue) / nullif(count(distinct order_id), 0) as avg_order_value
from {{ ref('fct_line_items') }}
group by 1
