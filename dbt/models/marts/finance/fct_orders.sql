-- ============================================================
-- fct_orders — Table de faits commandes (incrémentale)
-- KPI : le cœur de l'analyse finance et opérations
-- Matérialisation : incremental (merge sur order_id)
-- ============================================================
{{ config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='merge',
    merge_update_columns=[
        'status', 'payment_status', 'payment_succeeded',
        'total_amount', 'updated_at', 'shipped_at', 'delivered_at',
        'hours_to_ship', 'days_to_deliver', 'is_completed', 'is_lost'
    ],
    on_schema_change='sync_all_columns',
    tags=['finance', 'incremental', 'critical']
) }}

with enriched as (
    select * from {{ ref('int_orders_enriched') }}

    {% if is_incremental() %}
    -- En mode incrémental : retraiter les N derniers jours
    -- pour capturer les mises à jour tardives (statuts qui changent)
    where updated_at >= (
        select dateadd_macro(
            'day',
            -{{ var('incremental_lookback_days', 3) }},
            max(updated_at)
        )
        from {{ this }}
    )
    {% endif %}
)

select
    -- Clé primaire
    order_id,

    -- Dimensions
    customer_id,
    email,
    first_name || ' ' || last_name          as customer_name,
    customer_segment,
    country_code,
    channel,
    payment_method,
    payment_provider,

    -- Statuts
    status,
    payment_status,
    is_completed,
    is_lost,
    payment_succeeded,
    has_discount,
    has_coupon,

    -- Métriques financières
    subtotal,
    discount_amount,
    shipping_cost,
    total_amount,
    -- Marge estimée (à affiner avec les coûts produits)
    round(total_amount * 0.35, 2)           as estimated_margin,

    -- Métriques items
    nb_items,
    nb_distinct_products,
    total_units,

    -- Délais opérationnels
    round(hours_to_ship::numeric, 1)        as hours_to_ship,
    round(days_to_deliver::numeric, 1)      as days_to_deliver,

    -- Dates (dimensions temporelles)
    order_date,
    order_week,
    order_month,
    order_year,
    order_quarter,
    order_day_of_week,
    created_at,
    updated_at,
    shipped_at,
    delivered_at,
    paid_at

from enriched
