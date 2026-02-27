with source as (
    select *
    from {{ ref('stg_bike_status') }}
),

filtered as (
    select *
    from source
    {% if is_incremental() %}
        where last_reported_at > (
            select coalesce(max(last_reported_at), '1900-01-01')
            from {{ this }}
        )
    {% endif %}
),

enhanced as (
    select
        -- {{ dbt_utils.generate_surrogate_key(['bike_id', 'last_reported_at']) }} as bike_status_key,

        bike_id,
        status,
        battery_level,
        last_reported_at,
        notes,
        record_loaded_at,

        case 
            when status ilike '%available%' then 'AVAILABLE'
            when status ilike '%in_use%' then 'IN_USE'
            when status ilike '%maintenance%' then 'MAINTENANCE'
            when status ilike '%low_battery%' then 'LOW_BATTERY'
            else 'UNKNOWN'
        end as status_normalized
    from filtered
)

select * from enhanced
