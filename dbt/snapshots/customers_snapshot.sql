-- ============================================================
-- customers_snapshot — SCD Type 2 sur les clients
-- Capture chaque modification de segment, ville, pays
-- Usage : analyse historique du comportement client
-- ============================================================
{% snapshot customers_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='timestamp',
        updated_at='updated_at',
        invalidate_hard_deletes=True
    )
}}

select
    id                      as customer_id,
    lower(trim(email))      as email,
    trim(first_name)        as first_name,
    trim(last_name)         as last_name,
    trim(city)              as city,
    upper(trim(country_code)) as country_code,
    upper(trim(segment))    as segment,
    registered_at,
    updated_at
from {{ source('raw', 'customers') }}
where deleted_at is null

{% endsnapshot %}
