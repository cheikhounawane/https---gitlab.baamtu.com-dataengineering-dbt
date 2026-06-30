-- ============================================================
-- int_orders_enriched — Commandes + client + paiement + items
-- Matérialisation : ephemeral (inlinée comme CTE)
-- ============================================================
with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

payments as (
    -- Un seul paiement par commande (le plus récent)
    select distinct on (order_id)
        order_id,
        payment_method,
        payment_provider,
        payment_status,
        amount          as payment_amount,
        is_succeeded    as payment_succeeded,
        paid_at
    from {{ ref('stg_payments') }}
    order by order_id, created_at desc
),

order_item_agg as (
    -- Agrégation des lignes par commande
    select
        order_id,
        count(*)                            as nb_items,
        count(distinct product_id)          as nb_distinct_products,
        sum(quantity)                       as total_units,
        sum(net_price)                      as items_net_total,
        max(unit_price)                     as max_item_price,
        min(unit_price)                     as min_item_price
    from {{ ref('stg_order_items') }}
    group by 1
),

enriched as (
    select
        -- Clés
        o.order_id,
        o.customer_id,

        -- Infos commande
        o.status,
        o.channel,
        o.coupon_code,
        o.has_discount,
        o.has_coupon,
        o.is_completed,
        o.is_lost,

        -- Montants
        o.subtotal,
        o.discount_amount,
        o.shipping_cost,
        o.total_amount,
        o.currency,

        -- Infos client
        c.email,
        c.first_name,
        c.last_name,
        c.city,
        c.country_code,
        c.segment          as customer_segment,
        c.is_vip,
        c.is_b2b,
        c.registered_at    as customer_registered_at,

        -- Infos paiement
        coalesce(p.payment_method, 'unknown')   as payment_method,
        coalesce(p.payment_provider, 'unknown') as payment_provider,
        coalesce(p.payment_status, 'unknown')   as payment_status,
        coalesce(p.payment_succeeded, false)    as payment_succeeded,
        p.paid_at,

        -- Infos items agrégés
        coalesce(oi.nb_items, 0)                as nb_items,
        coalesce(oi.nb_distinct_products, 0)    as nb_distinct_products,
        coalesce(oi.total_units, 0)             as total_units,
        oi.max_item_price,
        oi.min_item_price,

        -- Délais
        o.hours_to_ship,
        o.days_to_deliver,

        -- Dates
        o.created_at,
        o.updated_at,
        o.shipped_at,
        o.delivered_at,
        date_trunc('day', o.created_at)::date   as order_date,
        date_trunc('week', o.created_at)::date  as order_week,
        date_trunc('month', o.created_at)::date as order_month,
        extract(year from o.created_at)::int    as order_year,
        extract(quarter from o.created_at)::int as order_quarter,
        extract(dow from o.created_at)::int     as order_day_of_week,  -- 0=Sunday

        -- Ancienneté client au moment de la commande
        case
            when c.registered_at is not null
            then extract(epoch from (o.created_at - c.registered_at)) / 86400
        end                                     as customer_age_days_at_order

    from orders o
    left join customers c   on o.customer_id = c.customer_id
    left join payments p    on o.order_id    = p.order_id
    left join order_item_agg oi on o.order_id = oi.order_id
)

select * from enriched
