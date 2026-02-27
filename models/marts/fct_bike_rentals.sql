{{ config(materialized='table') }}

with rentals as (
    select *
    from {{ ref('int_bike_rentals') }}
),

start_station as (
    select station_id
    from {{ ref('dim_stations') }}
),

end_station as (
    select station_id
    from {{ ref('dim_stations') }}
),

bikes as (
    select bike_id
    from {{ ref('dim_bikes') }}
)

select
    -- r.rental_key,
    r.rental_id,
    r.start_time,
    r.end_time,
    r.duration_min,
    r.user_type,
    r.user_type_normalized,
    r.record_loaded_at,

    -- dimension keys
    -- b.bike_key,
    -- ss.station_key as start_station_key,
    -- es.station_key as end_station_key

from rentals r
left join bikes b
    on r.bike_id = b.bike_id
left join start_station ss
    on r.station_start_id = ss.station_id
left join end_station es
    on r.station_end_id = es.station_id
