{{ config(materialized='table') }}

with latest as (
    select
        bike_id,
        status,
        status_normalized,
        battery_level,
        last_reported_at,
        notes,
        record_loaded_at,
        row_number() over (
            partition by bike_id
            order by last_reported_at desc
        ) as rn
    from {{ ref('int_bike_status') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['bike_id']) }} as bike_key,
    bike_id,
    status,
    status_normalized,
    battery_level,
    last_reported_at,
    notes,
    record_loaded_at
from latest
where rn = 1
