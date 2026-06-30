-- ============================================================
-- assert_no_negative_revenue.sql
-- Vérifie qu'aucune commande complétée n'a un revenu négatif
-- ============================================================
select
    order_id,
    total_amount,
    status
from {{ ref('fct_orders') }}
where is_completed = true
  and total_amount < 0
