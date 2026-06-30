-- ============================================================
-- fct_product_performance — Performance produits
-- KPI : ventes, marge, rotation par produit
-- ============================================================
{{ config(
    materialized='table',
    tags=['operations', 'daily']
) }}

with items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select order_id, is_completed, is_lost, order_date, order_month, channel, country_code
    from {{ ref('fct_orders') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

product_sales as (
    select
        i.product_id,
        date_trunc('month', o.order_date)::date     as month,
        o.channel,
        o.country_code,

        -- Volume
        count(distinct i.order_id)                  as nb_orders,
        sum(i.quantity)                             as units_sold,

        -- Revenue
        sum(case when o.is_completed then i.net_price else 0 end)   as net_revenue,
        sum(case when o.is_completed then i.gross_price else 0 end) as gross_revenue,

        -- Retours estimés
        count(case when o.is_lost then 1 end)       as lost_orders,
        sum(case when o.is_lost then i.quantity else 0 end) as returned_units

    from items i
    inner join orders o on i.order_id = o.order_id
    group by 1, 2, 3, 4
)

select
    ps.*,
    p.sku,
    p.product_name,
    p.category,
    p.subcategory,
    p.brand,
    p.unit_cost,
    p.unit_price,
    p.gross_margin      as unit_margin,
    p.margin_pct        as unit_margin_pct,

    -- Marge produit totale
    round((ps.net_revenue - (p.unit_cost * ps.units_sold))::numeric, 2) as total_margin,
    round(
        100.0 * (ps.net_revenue - (p.unit_cost * ps.units_sold))
        / nullif(ps.net_revenue, 0)
    , 2)                                                                as total_margin_pct,

    -- Taux de retour
    round(100.0 * ps.returned_units / nullif(ps.units_sold, 0), 2)     as return_rate_pct

from product_sales ps
inner join products p on ps.product_id = p.product_id
