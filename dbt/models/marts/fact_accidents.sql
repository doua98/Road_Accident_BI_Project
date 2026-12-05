-- Gold fact table: road accidents
-- Connects each accident to the four dimension tables.

SELECT
    s.accident_id,

    l.location_id,
    r.road_id,
    v.vehicle_id,
    t.time_id,

    s.number_of_vehicles,
    s.number_of_casualties,
    s.accident_severity,
    s.collision_type,
    s.cause_of_accident

FROM {{ ref('stg_accidents_clean') }} s

LEFT JOIN {{ ref('dim_location') }} l
    ON l.accident_area = CASE
        WHEN s.accident_area IS NULL
            THEN 'Unknown / Not recorded'
        WHEN s.accident_area = 'Rural village areasOffice areas'
            THEN 'Unclassified / malformed source value'
        ELSE s.accident_area
    END

LEFT JOIN {{ ref('dim_road') }} r
    ON r.lanes_or_medians IS NOT DISTINCT FROM s.lanes_or_medians
    AND r.road_alignment IS NOT DISTINCT FROM s.road_alignment
    AND r.junction_type IS NOT DISTINCT FROM s.junction_type
    AND r.road_surface_type IS NOT DISTINCT FROM s.road_surface_type
    AND r.road_surface_conditions IS NOT DISTINCT FROM s.road_surface_conditions

LEFT JOIN {{ ref('dim_vehicle') }} v
    ON v.vehicle_type IS NOT DISTINCT FROM s.vehicle_type
    AND v.vehicle_movement IS NOT DISTINCT FROM s.vehicle_movement
    AND v.vehicle_driver_relation IS NOT DISTINCT FROM s.vehicle_driver_relation
    AND v.driving_experience IS NOT DISTINCT FROM s.driving_experience

LEFT JOIN {{ ref('dim_time_conditions') }} t
    ON t.accident_time IS NOT DISTINCT FROM s.accident_time
    AND t.day_of_week IS NOT DISTINCT FROM s.day_of_week
    AND t.light_conditions IS NOT DISTINCT FROM s.light_conditions
    AND t.weather_conditions IS NOT DISTINCT FROM s.weather_conditions