-- ============================================================
-- fct_daily_revenue — KPIs financiers quotidiens
-- Granularité : jour × canal × pays
-- Table principale pour les dashboards finance
-- ============================================================
{{ config(
    materialized='table',
    tags=['finance', 'daily', 'kpi'],
    post_hook=[
        "grant select on {{ this }} to dbt_user"
    ]
) }}

with orders as (
    select * from {{ ref('fct_orders') }}
    where order_date >= '{{ var("start_date") }}'
),

daily_metrics as (
    select
        order_date                              as date,
        channel,
        country_code,
        customer_segment,
        payment_method,

        -- Volume
        count(distinct order_id)                as nb_orders,
        count(distinct customer_id)             as nb_customers,
        count(distinct case when is_completed then customer_id end) as nb_paying_customers,

        -- Revenue
        sum(case when is_completed then total_amount else 0 end)     as gross_revenue,
        sum(case when is_completed then estimated_margin else 0 end) as gross_margin,
        sum(case when is_completed then discount_amount else 0 end)  as total_discounts,
        sum(case when is_completed then shipping_cost else 0 end)    as shipping_revenue,

        -- Valeurs moyennes
        avg(case when is_completed then total_amount end)            as avg_order_value,
        avg(case when is_completed then nb_items::float end)         as avg_items_per_order,

        -- Taux
        round(
            100.0 * count(case when is_completed then 1 end)
            / nullif(count(*), 0)
        , 2)                                    as completion_rate_pct,

        round(
            100.0 * count(case when is_lost then 1 end)
            / nullif(count(*), 0)
        , 2)                                    as cancellation_rate_pct,

        -- Délais opérationnels
        avg(case when is_completed then hours_to_ship end)           as avg_hours_to_ship,
        avg(case when is_completed then days_to_deliver end)         as avg_days_to_deliver

    from orders
    group by 1, 2, 3, 4, 5
)

select
    *,
    -- Marge %
    round(
        100.0 * gross_margin / nullif(gross_revenue, 0)
    , 2)                                        as margin_pct,
    -- Revenue net (après remises)
    round(gross_revenue - total_discounts, 2)   as net_revenue

from daily_metrics
order by date desc, channel
