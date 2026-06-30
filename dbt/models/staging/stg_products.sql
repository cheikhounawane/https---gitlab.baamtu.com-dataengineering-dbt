-- ============================================================
-- stg_products
-- ============================================================
with source as (
    select * from {{ source('raw', 'products') }}
)

select
    id                                          as product_id,
    upper(trim(sku))                            as sku,
    trim(name)                                  as product_name,
    initcap(trim(category))                     as category,
    initcap(trim(subcategory))                  as subcategory,
    initcap(trim(brand))                        as brand,
    round(unit_cost::numeric, 2)                as unit_cost,
    round(unit_price::numeric, 2)               as unit_price,
    -- Marge brute
    round((unit_price - unit_cost)::numeric, 2) as gross_margin,
    round(
        case when unit_price > 0
        then ((unit_price - unit_cost) / unit_price) * 100
        else 0 end
    , 2)                                        as margin_pct,
    is_active,
    created_at::timestamp                       as created_at,
    updated_at::timestamp                       as updated_at,
    _loaded_at                                  as source_loaded_at
from source
where id is not null
  and sku is not null
  and unit_price > 0
