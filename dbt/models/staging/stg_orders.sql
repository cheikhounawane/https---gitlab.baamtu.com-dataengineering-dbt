-- ============================================================
-- stg_orders — Nettoyage et normalisation des commandes
-- Source : raw_data.orders
-- ============================================================
with source as (
    select * from {{ source('raw', 'orders') }}
),

cleaned as (
    select
        -- Identifiants
        id                                          as order_id,
        customer_id,

        -- Statut et canal (normalisés en minuscules)
        lower(trim(status))                         as status,
        lower(trim(channel))                        as channel,

        -- Coupon
        upper(trim(coupon_code))                    as coupon_code,

        -- Montants (en euros, arrondis à 2 décimales)
        round(subtotal::numeric, 2)                 as subtotal,
        round(discount_amount::numeric, 2)          as discount_amount,
        round(shipping_cost::numeric, 2)            as shipping_cost,
        round(total_amount::numeric, 2)             as total_amount,
        upper(trim(currency))                       as currency,

        -- Flags métier
        (lower(trim(status)) = 'completed')         as is_completed,
        (lower(trim(status)) in ('cancelled','refunded')) as is_lost,
        (discount_amount > 0)                       as has_discount,
        (coupon_code is not null)                   as has_coupon,

        -- Dates
        created_at::timestamp                       as created_at,
        updated_at::timestamp                       as updated_at,
        shipped_at::timestamp                       as shipped_at,
        delivered_at::timestamp                     as delivered_at,

        -- Métriques dérivées
        case
            when shipped_at is not null and created_at is not null
            then extract(epoch from (shipped_at - created_at)) / 3600
        end                                         as hours_to_ship,

        case
            when delivered_at is not null and shipped_at is not null
            then extract(epoch from (delivered_at - shipped_at)) / 86400
        end                                         as days_to_deliver,

        -- Métadonnées
        _loaded_at                                  as source_loaded_at

    from source
    where id is not null
      and customer_id is not null
      and total_amount is not null
      and total_amount >= 0
)

select * from cleaned
