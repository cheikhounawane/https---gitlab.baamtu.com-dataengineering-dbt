-- ============================================================
-- dim_customers — Dimension clients enrichie (SCD1)
-- Inclut métriques comportementales + segment RFM
-- ============================================================
{{ config(
    materialized='table',
    tags=['marketing', 'weekly']
) }}

with customers as (
    select * from {{ ref('stg_customers') }}
),

metrics as (
    select * from {{ ref('int_customer_metrics') }}
),

country_ref as (
    select * from {{ ref('country_codes') }}
)

select
    -- Clé primaire
    c.customer_id,

    -- Identité
    c.email,
    c.first_name,
    c.last_name,
    c.first_name || ' ' || c.last_name          as full_name,
    c.phone,

    -- Localisation
    c.city,
    c.country_code,
    coalesce(cr.name, c.country_code)           as country_name,
    coalesce(cr.region, 'Unknown')              as region,
    coalesce(cr.continent, 'Unknown')           as continent,

    -- Segmentation
    c.segment,
    c.is_active,
    c.is_vip,
    c.is_b2b,

    -- Métriques comportementales
    coalesce(m.total_orders, 0)                 as total_orders,
    coalesce(m.total_revenue, 0)                as total_revenue,
    coalesce(m.avg_order_value, 0)              as avg_order_value,
    coalesce(m.ltv, 0)                          as ltv,
    m.first_order_date,
    m.last_order_date,
    m.days_since_last_order,
    m.customer_lifespan_days,
    m.primary_channel,

    -- Segment RFM
    coalesce(m.rfm_segment, 'New')              as rfm_segment,

    -- Flag "a commandé"
    (m.total_orders > 0)                        as has_ordered,
    (m.total_orders > 1)                        as is_repeat_customer,

    -- Dates
    c.registered_at,
    c.updated_at

from customers c
left join metrics m      on c.customer_id = m.customer_id
left join country_ref cr on c.country_code = cr.code
where c.is_active = true
