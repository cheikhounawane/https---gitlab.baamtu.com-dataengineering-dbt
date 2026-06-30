-- ============================================================
-- fct_customer_cohorts — Analyse de cohortes mensuelles
-- KPI marketing fondamental : rétention client
-- ============================================================
{{ config(
    materialized='table',
    tags=['marketing', 'weekly']
) }}

with orders as (
    select * from {{ ref('fct_orders') }}
    where is_completed = true
),

-- Première commande par client = cohorte
first_orders as (
    select
        customer_id,
        min(order_month)                as cohort_month,
        min(order_date)                 as first_order_date
    from orders
    group by customer_id
),

-- Toutes les commandes avec numéro de période
order_periods as (
    select
        o.order_id,
        o.customer_id,
        o.order_month,
        o.total_amount,
        f.cohort_month,
        -- Numéro de période depuis la cohorte (0 = mois d'acquisition)
        (
            extract(year from o.order_month) * 12 + extract(month from o.order_month)
        ) - (
            extract(year from f.cohort_month) * 12 + extract(month from f.cohort_month)
        )                               as period_number
    from orders o
    inner join first_orders f on o.customer_id = f.customer_id
),

cohort_data as (
    select
        cohort_month,
        period_number,
        count(distinct customer_id)     as nb_customers,
        sum(total_amount)               as cohort_revenue,
        avg(total_amount)               as avg_order_value
    from order_periods
    group by 1, 2
),

-- Taille initiale de chaque cohorte
cohort_sizes as (
    select
        cohort_month,
        nb_customers                    as cohort_size
    from cohort_data
    where period_number = 0
)

select
    cd.cohort_month,
    cd.period_number,
    cd.nb_customers,
    cs.cohort_size,
    round(100.0 * cd.nb_customers / nullif(cs.cohort_size, 0), 2) as retention_rate_pct,
    round(cd.cohort_revenue::numeric, 2)                           as cohort_revenue,
    round(cd.avg_order_value::numeric, 2)                          as avg_order_value,
    round(cd.cohort_revenue / nullif(cs.cohort_size, 0), 2)        as revenue_per_cohort_customer

from cohort_data cd
inner join cohort_sizes cs on cd.cohort_month = cs.cohort_month
order by cd.cohort_month, cd.period_number
