-- ============================================================
-- stg_payments
-- ============================================================
with source as (
    select * from {{ source('raw', 'payments') }}
)

select
    id                                          as payment_id,
    order_id,
    lower(trim(method))                         as payment_method,
    lower(trim(provider))                       as payment_provider,
    lower(trim(status))                         as payment_status,
    round(amount::numeric, 2)                   as amount,
    upper(trim(currency))                       as currency,
    trim(transaction_ref)                       as transaction_ref,
    (lower(trim(status)) = 'succeeded')         as is_succeeded,
    (lower(trim(status)) = 'refunded')          as is_refunded,
    (lower(trim(status)) = 'failed')            as is_failed,
    paid_at::timestamp                          as paid_at,
    created_at::timestamp                       as created_at,
    _loaded_at                                  as source_loaded_at
from source
where id is not null
  and order_id is not null
  and amount >= 0
