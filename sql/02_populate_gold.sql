
-- =====================================================
-- ROAD ACCIDENTS BI PROJECT
-- POPULATE GOLD DATA WAREHOUSE
-- Source: silver.accidents_clean
-- =====================================================

-- 1. Populate location dimension
INSERT INTO gold.dim_location (accident_area)
SELECT DISTINCT
    CASE
        WHEN "Area_accident_occured" = 'Rural village areasOffice areas'
        THEN 'Unclassified / malformed source value'
        ELSE "Area_accident_occured"
    END
FROM silver.accidents_clean
WHERE "Area_accident_occured" IS NOT NULL
ON CONFLICT (accident_area) DO NOTHING;

-- Add a category for missing accident locations
INSERT INTO gold.dim_location (accident_area)
VALUES ('Unknown / Not recorded')
ON CONFLICT (accident_area) DO NOTHING;


-- 2. Populate road dimension
INSERT INTO gold.dim_road (
    lanes_or_medians,
    road_alignment,
    junction_type,
    road_surface_type,
    road_surface_conditions
)
SELECT DISTINCT
    "Lanes_or_Medians",
    "Road_allignment",
    "Types_of_Junction",
    "Road_surface_type",
    "Road_surface_conditions"
FROM silver.accidents_clean
ON CONFLICT (
    lanes_or_medians,
    road_alignment,
    junction_type,
    road_surface_type,
    road_surface_conditions
) DO NOTHING;


-- 3. Populate vehicle dimension
INSERT INTO gold.dim_vehicle (
    vehicle_type,
    vehicle_movement,
    vehicle_driver_relation,
    driving_experience
)
SELECT DISTINCT
    "Type_of_vehicle",
    "Vehicle_movement",
    "Vehicle_driver_relation",
    "Driving_experience"
FROM silver.accidents_clean
ON CONFLICT (
    vehicle_type,
    vehicle_movement,
    vehicle_driver_relation,
    driving_experience
) DO NOTHING;


-- 4. Populate time and conditions dimension
INSERT INTO gold.dim_time_conditions (
    accident_time,
    day_of_week,
    light_conditions,
    weather_conditions
)
SELECT DISTINCT
    "Time",
    "Day_of_week",
    "Light_conditions",
    "Weather_conditions"
FROM silver.accidents_clean
ON CONFLICT (
    accident_time,
    day_of_week,
    light_conditions,
    weather_conditions
) DO NOTHING;


-- 5. Populate accident fact table
INSERT INTO gold.fact_accidents (
    accident_id,
    location_id,
    road_id,
    vehicle_id,
    time_id,
    number_of_vehicles,
    number_of_casualties,
    accident_severity,
    collision_type,
    cause_of_accident
)
SELECT
    s.accident_id,
    l.location_id,
    r.road_id,
    v.vehicle_id,
    t.time_id,
    s."Number_of_vehicles_involved",
    s."Number_of_casualties",
    s."Accident_severity",
    s."Type_of_collision",
    s."Cause_of_accident"

FROM silver.accidents_clean s

LEFT JOIN gold.dim_location l
    ON l.accident_area = CASE
        WHEN s."Area_accident_occured" IS NULL
        THEN 'Unknown / Not recorded'

        WHEN s."Area_accident_occured" = 'Rural village areasOffice areas'
        THEN 'Unclassified / malformed source value'

        ELSE s."Area_accident_occured"
    END

LEFT JOIN gold.dim_road r
    ON r.lanes_or_medians IS NOT DISTINCT FROM s."Lanes_or_Medians"
    AND r.road_alignment IS NOT DISTINCT FROM s."Road_allignment"
    AND r.junction_type IS NOT DISTINCT FROM s."Types_of_Junction"
    AND r.road_surface_type IS NOT DISTINCT FROM s."Road_surface_type"
    AND r.road_surface_conditions IS NOT DISTINCT FROM s."Road_surface_conditions"

LEFT JOIN gold.dim_vehicle v
    ON v.vehicle_type IS NOT DISTINCT FROM s."Type_of_vehicle"
    AND v.vehicle_movement IS NOT DISTINCT FROM s."Vehicle_movement"
    AND v.vehicle_driver_relation IS NOT DISTINCT FROM s."Vehicle_driver_relation"
    AND v.driving_experience IS NOT DISTINCT FROM s."Driving_experience"

LEFT JOIN gold.dim_time_conditions t
    ON t.accident_time IS NOT DISTINCT FROM s."Time"
    AND t.day_of_week IS NOT DISTINCT FROM s."Day_of_week"
    AND t.light_conditions IS NOT DISTINCT FROM s."Light_conditions"
    AND t.weather_conditions IS NOT DISTINCT FROM s."Weather_conditions"

ON CONFLICT (accident_id) DO NOTHING;


-- 6. Display loading results
SELECT 'dim_location' AS table_name, COUNT(*) AS total_rows
FROM gold.dim_location

UNION ALL

SELECT 'dim_road', COUNT(*)
FROM gold.dim_road

UNION ALL

SELECT 'dim_vehicle', COUNT(*)
FROM gold.dim_vehicle

UNION ALL

SELECT 'dim_time_conditions', COUNT(*)
FROM gold.dim_time_conditions

UNION ALL

SELECT 'fact_accidents', COUNT(*)
FROM gold.fact_accidents;
