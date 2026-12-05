-- Gold dimension: vehicle characteristics
-- One row for each distinct combination of vehicle attributes.

WITH vehicles AS (

    SELECT DISTINCT
        vehicle_type,
        vehicle_movement,
        vehicle_driver_relation,
        driving_experience

    FROM {{ ref('stg_accidents_clean') }}

)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            vehicle_type NULLS FIRST,
            vehicle_movement NULLS FIRST,
            vehicle_driver_relation NULLS FIRST,
            driving_experience NULLS FIRST
    )::INTEGER AS vehicle_id,

    vehicle_type,
    vehicle_movement,
    vehicle_driver_relation,
    driving_experience

FROM vehicles