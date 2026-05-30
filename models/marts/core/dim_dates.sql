-- A date dimension generated programmatically with dbt_utils.date_spine. A
-- proper date dimension lets BI tools do period-over-period analysis, fiscal
-- calendars, etc. TPC-H order dates span 1992-1998, so we cover that range.
with date_spine as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('1992-01-01' as date)",
        end_date="cast('1999-01-01' as date)"
    ) }}
)
select
    cast(date_day as date)                  as date_day,
    extract(year    from date_day)          as year_number,
    extract(quarter from date_day)          as quarter_number,
    extract(month   from date_day)          as month_number,
    to_char(date_day, 'YYYY-MM')            as year_month,
    to_char(date_day, 'MMMM')               as month_name,
    extract(dayofweek from date_day)        as day_of_week,
    (extract(dayofweek from date_day) in (0, 6)) as is_weekend
from date_spine
