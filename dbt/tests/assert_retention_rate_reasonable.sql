-- ============================================================
-- assert_retention_rate_reasonable.sql
-- La rétention à M+1 ne doit pas dépasser 95% (signe de données dupliquées)
-- ============================================================
select
    cohort_month,
    period_number,
    retention_rate_pct
from {{ ref('fct_customer_cohorts') }}
where period_number = 1
  and retention_rate_pct > 95
