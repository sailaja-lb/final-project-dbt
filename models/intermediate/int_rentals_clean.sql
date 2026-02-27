{{ config(
    materialized = 'table'
) }}
with rentals as (
    select *
    from {{ ref('stg_bike_rentals') }}
),

-- ensure only valid stations
valid_stations as (
    select station_id
    from {{ ref('stg_stations') }}
),

-- ensure only valid bikes
valid_bikes as (
    select bike_id
    from {{ ref('stg_bike_status') }}
),

filtered as (
    select r.*
    from rentals r
    inner join valid_bikes b
        on r.bike_id = b.bike_id
    inner join valid_stations ss
        on r.station_start_id = ss.station_id
    inner join valid_stations es
        on r.station_end_id = es.station_id
    {% if is_incremental() %}
        where r.start_time > (
            select coalesce(max(start_time), '1900-01-01')
            from {{ this }}
        )
    {% endif %}
),

cleaned as (
    select
        {{ dbt_utils.generate_surrogate_key(['rental_id']) }} as rental_key,

        rental_id,
        bike_id,

        -- standardize capitalization
        initcap(user_type) as user_type,

        start_time,
        end_time,
        station_start_id,
        station_end_id,

        -- correct duration_min
        datediff('minute', start_time, end_time) as duration_min,

        -- promo_applied,

        -- fill missing route_type
        coalesce(route_type, 'unknown') as route_type,

        record_loaded_at
    from filtered
)

select * from cleaned
