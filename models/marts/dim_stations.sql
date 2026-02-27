{{ config(materialized='table') }}

with base as (
    select *
    from {{ ref('int_stations') }}
    where station_status_normalized = 'ACTIVE'
),

final as (
    select
        station_id,
        station_name,
        capacity,
        capacity_category,
        latitude,
        longitude,
        status as raw_status,
        station_status_normalized,
        updated_at,
        record_loaded_at,

        to_geography(
            concat('POINT(', longitude, ' ', latitude, ')')
        ) as lat_long
    from base
)

select * from final
