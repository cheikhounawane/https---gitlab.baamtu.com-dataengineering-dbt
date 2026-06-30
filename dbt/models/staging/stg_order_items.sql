-- ============================================================
-- stg_order_items
-- ============================================================
with source as (
    select * from {{ source('raw', 'order_items') }}
)

select
    id                                      as item_id,
    order_id,
    product_id,
    quantity,
    round(unit_price::numeric, 2)           as unit_price,
    round(total_price::numeric, 2)          as total_price,
    round(discount::numeric, 2)             as discount,
    round((total_price - discount)::numeric, 2) as net_price,
    round((unit_price * quantity)::numeric, 2)  as gross_price,
    created_at::timestamp                   as created_at,
    _loaded_at                              as source_loaded_at
from source
where id is not null
  and order_id is not null
  and product_id is not null
  and quantity > 0
