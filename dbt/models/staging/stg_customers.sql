-- ============================================================
-- stg_customers — Nettoyage et normalisation des clients
-- Source : raw_data.customers
-- ============================================================
with source as (
    select * from {{ source('raw', 'customers') }}
),

cleaned as (
    select
        -- Identifiants
        id                                          as customer_id,

        -- Contact (normalisé)
        lower(trim(email))                          as email,
        initcap(trim(first_name))                   as first_name,
        initcap(trim(last_name))                    as last_name,
        trim(phone)                                 as phone,

        -- Localisation
        initcap(trim(city))                         as city,
        upper(trim(country_code))                   as country_code,

        -- Segmentation
        upper(trim(segment))                        as segment,

        -- Flags métier
        (deleted_at is null)                        as is_active,
        (upper(trim(segment)) = 'VIP')              as is_vip,
        (upper(trim(segment)) = 'B2B')              as is_b2b,

        -- Dates
        registered_at::timestamp                    as registered_at,
        updated_at::timestamp                       as updated_at,
        deleted_at::timestamp                       as deleted_at,

        -- Métadonnées pipeline
        _loaded_at                                  as source_loaded_at

    from source
    -- Exclure les lignes sans email (données corrompues)
    where email is not null
      and trim(email) != ''
)

select * from cleaned
