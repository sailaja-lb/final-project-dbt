{{ config(
    materialized = 'incremental',
    unique_key   = 'rental_id'
) }}

with source as (
    select *
    from {{ ref('stg_bike_rentals') }}
),

filtered as (
    select *
    from source
    {% if is_incremental() %}
        where start_time > (
            select coalesce(max(start_time), '1900-01-01')
            from {{ this }}
        )
    {% endif %}
),

enhanced as (
    select
        -- md5(cast(rental_id as string)) as rental_key,
        rental_id,
        bike_id,
        station_start_id,
        station_end_id,
        start_time,
        end_time,
        duration_min,
        user_type,
        extra,
        record_loaded_at,

        case 
            when user_type ilike '%member%' then 'MEMBER'
            when user_type ilike '%casual%' then 'CASUAL'
            else 'UNKNOWN'
        end as user_type_normalized
    from filtered
)

select * from enhanced
