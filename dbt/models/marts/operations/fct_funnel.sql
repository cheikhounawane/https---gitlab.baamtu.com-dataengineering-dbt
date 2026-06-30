-- ============================================================
-- fct_funnel — Entonnoir de conversion quotidien
-- Sessions → Ajout panier → Commandes → Paiements
-- ============================================================
{{ config(
    materialized='table',
    tags=['marketing', 'operations', 'daily']
) }}

with sessions_daily as (
    select
        session_date                as date,
        traffic_source,
        device_type,
        country_code,
        count(distinct session_id)  as total_sessions,
        count(distinct case when is_identified then session_id end) as identified_sessions,
        count(distinct case when converted then session_id end)     as converted_sessions,
        avg(duration_minutes)       as avg_session_duration_min,
        avg(pages_viewed)           as avg_pages_per_session,
        sum(case when engagement_category = 'bounce' then 1 else 0 end) as bounces
    from {{ ref('stg_sessions') }}
    where session_date >= '{{ var("start_date") }}'
    group by 1, 2, 3, 4
),

orders_daily as (
    select
        order_date                  as date,
        channel,
        country_code,
        count(distinct order_id)    as total_orders,
        count(distinct case when is_completed then order_id end)    as completed_orders,
        count(distinct case when is_lost then order_id end)         as lost_orders,
        sum(case when is_completed then total_amount else 0 end)    as revenue
    from {{ ref('fct_orders') }}
    group by 1, 2, 3
)

select
    s.date,
    s.traffic_source,
    s.device_type,
    s.country_code,

    -- Funnel sessions
    s.total_sessions,
    s.identified_sessions,
    s.converted_sessions,
    s.avg_session_duration_min,
    s.avg_pages_per_session,
    s.bounces,

    -- Taux de rebond
    round(100.0 * s.bounces / nullif(s.total_sessions, 0), 2)          as bounce_rate_pct,

    -- Taux conversion sessions → commandes
    round(100.0 * s.converted_sessions / nullif(s.total_sessions, 0), 2) as session_conversion_pct,

    -- Commandes (jointes sur date + pays, channel ≈ source)
    coalesce(o.total_orders, 0)     as total_orders,
    coalesce(o.completed_orders, 0) as completed_orders,
    coalesce(o.revenue, 0)          as revenue,

    -- Revenue par session
    round(coalesce(o.revenue, 0) / nullif(s.total_sessions, 0), 4)     as revenue_per_session

from sessions_daily s
left join orders_daily o
    on s.date = o.date
    and s.country_code = o.country_code
order by s.date desc
