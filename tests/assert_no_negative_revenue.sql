-- A SINGULAR test: just a SQL query. The test PASSES when it returns zero rows.
-- Net revenue should never be negative; if any row is, this fails the build.
-- Singular tests are how you express bespoke business rules that the generic
-- tests (unique/not_null/etc.) can't capture.
select
    line_item_id,
    net_revenue
from {{ ref('fct_line_items') }}
where net_revenue < 0
