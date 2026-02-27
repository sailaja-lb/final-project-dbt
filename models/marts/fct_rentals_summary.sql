{{ config(
    materialized = 'table'
) }}

with rentals as (
    select
        rental_id,
        station_start_id as station_id,
        date_trunc('hour', start_time) as hour,
        duration_min,
        user_type
    from {{ ref('int_rentals_clean') }}
),

aggregated as (
    select
        station_id,
        hour,
        count(*) as total_rentals,
        avg(duration_min) as avg_duration_min,
        count_if(user_type = 'Subscriber') as subscriber_count,
        count_if(user_type = 'Casual') as casual_count
    from rentals
    group by station_id, hour
)

select * from aggregated
