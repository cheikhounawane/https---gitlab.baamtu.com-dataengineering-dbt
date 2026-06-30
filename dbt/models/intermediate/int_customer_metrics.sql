-- ============================================================
-- int_customer_metrics — Métriques agrégées par client
-- ============================================================
with orders as (
    select * from {{ ref('int_orders_enriched') }}
    where is_completed = true
),

customer_orders as (
    select
        customer_id,

        -- Volumes
        count(distinct order_id)                        as total_orders,
        sum(total_amount)                               as total_revenue,
        avg(total_amount)                               as avg_order_value,
        sum(total_units)                                as total_units_bought,

        -- Comportement
        count(distinct channel)                         as nb_channels_used,
        count(distinct payment_method)                  as nb_payment_methods,
        sum(case when has_discount then 1 else 0 end)   as orders_with_discount,
        avg(discount_amount)                            as avg_discount,

        -- Temporalité
        min(order_date)                                 as first_order_date,
        max(order_date)                                 as last_order_date,
        max(order_date) - min(order_date)               as customer_lifespan_days,

        -- Recence
        current_date - max(order_date)                  as days_since_last_order

    from orders
    group by customer_id
)

select
    co.*,

    -- LTV proxy (revenu total)
    round(total_revenue::numeric, 2)                    as ltv,

    -- Canal principal
    (
        select channel from {{ ref('int_orders_enriched') }} o2
        where o2.customer_id = co.customer_id and o2.is_completed
        group by channel order by count(*) desc limit 1
    )                                                   as primary_channel,

    -- Segment RFM simplifié
    case
        when days_since_last_order <= 30 and total_orders >= 5 then 'Champion'
        when days_since_last_order <= 60 and total_orders >= 3 then 'Loyal'
        when days_since_last_order <= 90 then 'Active'
        when days_since_last_order <= 180 then 'At Risk'
        else 'Churned'
    end                                                 as rfm_segment

from customer_orders co
