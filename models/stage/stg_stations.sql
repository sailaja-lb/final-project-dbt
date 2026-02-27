with source as (
    select *
    from {{ source('raw', 'stations_raw') }}
),

updated as (
    select
        station_id,
        name,
        latitude,
        longitude,
        status,
        capacity,
        updated_at,
        _ingested_at
    from source
),

typed as (
    select
        station_id::string        as station_id,
        name::string              as station_name,
        latitude::float           as latitude,
        longitude::float          as longitude,
        status::string            as status,
        capacity::number          as capacity,
        updated_at::timestamp     as updated_at,
        _ingested_at::timestamp as record_loaded_at
    from updated
)

select * from typed
