-- Gold dimension: accident time and environmental conditions
-- One row for each distinct combination of time-related attributes.

WITH time_conditions AS (

    SELECT DISTINCT
        accident_time,
        day_of_week,
        light_conditions,
        weather_conditions

    FROM {{ ref('stg_accidents_clean') }}

)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            accident_time NULLS FIRST,
            day_of_week NULLS FIRST,
            light_conditions NULLS FIRST,
            weather_conditions NULLS FIRST
    )::INTEGER AS time_id,

    accident_time,
    day_of_week,
    light_conditions,
    weather_conditions

FROM time_conditions