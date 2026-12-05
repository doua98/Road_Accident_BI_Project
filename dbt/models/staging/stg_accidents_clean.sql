-- Staging model: cleaned road accident data
-- Source: silver.accidents_clean
-- Purpose: prepare the Silver data for Gold transformations.

SELECT
    accident_id,

    "Time" AS accident_time,
    "Day_of_week" AS day_of_week,

    "Area_accident_occured" AS accident_area,

    "Lanes_or_Medians" AS lanes_or_medians,
    "Road_allignment" AS road_alignment,
    "Types_of_Junction" AS junction_type,
    "Road_surface_type" AS road_surface_type,
    "Road_surface_conditions" AS road_surface_conditions,

    "Type_of_vehicle" AS vehicle_type,
    "Vehicle_movement" AS vehicle_movement,
    "Vehicle_driver_relation" AS vehicle_driver_relation,
    "Driving_experience" AS driving_experience,

    "Light_conditions" AS light_conditions,
    "Weather_conditions" AS weather_conditions,

    "Number_of_vehicles_involved" AS number_of_vehicles,
    "Number_of_casualties" AS number_of_casualties,

    "Accident_severity" AS accident_severity,
    "Type_of_collision" AS collision_type,
    "Cause_of_accident" AS cause_of_accident

FROM silver.accidents_clean