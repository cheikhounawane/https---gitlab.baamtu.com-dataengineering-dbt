-- ============================================================
-- stg_sessions
-- ============================================================
with source as (
    select * from {{ source('raw', 'sessions') }}
)

select
    id                                          as row_id,
    session_id,
    customer_id,
    lower(trim(source))                         as traffic_source,
    lower(trim(medium))                         as traffic_medium,
    trim(campaign)                              as campaign,
    lower(trim(device_type))                    as device_type,
    upper(trim(country_code))                   as country_code,
    pages_viewed,
    duration_seconds,
    round(duration_seconds / 60.0, 2)           as duration_minutes,
    converted,
    started_at::timestamp                       as started_at,
    ended_at::timestamp                         as ended_at,
    date_trunc('day', started_at)::date         as session_date,
    -- Catégorie de durée
    case
        when duration_seconds < 30 then 'bounce'
        when duration_seconds < 120 then 'short'
        when duration_seconds < 300 then 'medium'
        else 'long'
    end                                         as engagement_category,
    (customer_id is not null)                   as is_identified,
    _loaded_at                                  as source_loaded_at
from source
where session_id is not null
  and started_at is not null
