with source as (
    select *
    from {{ source('raw', 'bike_rentals_raw') }}
),

updated as (
    select
        rental_id,
        bike_id,
        station_start_id,
        station_end_id,
        start_time,
        end_time,
        user_type,
        duration_min,
        extra,
        _ingested_at
    from source
),

typed as (
    select
        rental_id::string          as rental_id,
        bike_id::string            as bike_id,
        station_start_id::string   as station_start_id,
        station_end_id::string     as station_end_id,
        start_time::timestamp      as start_time,
        end_time::timestamp        as end_time,
        user_type::string          as user_type,
        duration_min::number       as duration_min,
        extra::object              as extra,
        _ingested_at::timestamp as record_loaded_at,
        'unknown' as route_type
    from updated
)

select * from typed
