with source as (
    select *
    from {{ source('raw', 'bike_status_raw') }}
),

updated as (
    select
        bike_id,
        status,
        battery_level,
        last_reported,
        notes,
        _ingested_at
    from source
),

typed as (
    select
        bike_id::string            as bike_id,
        status::string             as status,
        battery_level::number      as battery_level,
        last_reported::timestamp   as last_reported_at,
        notes::string              as notes,
        _ingested_at::timestamp as record_loaded_at
    from updated
)

select * from typed
