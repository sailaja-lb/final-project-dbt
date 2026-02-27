{{ config(
    materialized = 'incremental',
    unique_key   = 'station_id'
) }}

with source as (
    select *
    from {{ ref('stg_stations') }}
),

filtered as (
    select *
    from source
    {% if is_incremental() %}
        where updated_at > (
            select coalesce(max(updated_at), '1900-01-01')
            from {{ this }}
        )
    {% endif %}
),

enhanced as (
    select
        -- {{ dbt_utils.generate_surrogate_key(['station_id', 'updated_at']) }} as station_key,

        station_id,
        station_name,
        latitude,
        longitude,
        capacity,
        status,
        updated_at,
        record_loaded_at,

        case 
            when status ilike '%active%' then 'ACTIVE'
            when status ilike '%inactive%' then 'INACTIVE'
            when status ilike '%maintenance%' then 'MAINTENANCE'
            else 'UNKNOWN'
        end as station_status_normalized,

        case
            when capacity < 10 then 'SMALL'
            when capacity between 10 and 30 then 'MEDIUM'
            else 'LARGE'
        end as capacity_category
    from filtered
)

select * from enhanced
