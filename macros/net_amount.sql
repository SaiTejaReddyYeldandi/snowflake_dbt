{#
    net_amount(price_column, discount_column)
    ------------------------------------------
    Net revenue = list price minus the discount. Defining this once as a macro
    means the formula lives in exactly one place; if Finance ever redefines
    "net", we change it here and every model updates. This is the kind of DRY,
    governed business logic interviewers like to see.
#}
{% macro net_amount(price_column, discount_column) %}
    ({{ price_column }} * (1 - {{ discount_column }}))
{% endmacro %}
