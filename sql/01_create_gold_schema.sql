
-- =====================================================
-- ROAD ACCIDENTS BI PROJECT
-- GOLD DATA WAREHOUSE
-- =====================================================

-- Create the Gold schema
CREATE SCHEMA IF NOT EXISTS gold;

-- 1. Dimension: Accident area
CREATE TABLE IF NOT EXISTS gold.dim_location (
    location_id SERIAL PRIMARY KEY,
    accident_area TEXT UNIQUE
);

-- 2. Dimension: Road characteristics
CREATE TABLE IF NOT EXISTS gold.dim_road (
    road_id SERIAL PRIMARY KEY,
    lanes_or_medians TEXT,
    road_alignment TEXT,
    junction_type TEXT,
    road_surface_type TEXT,
    road_surface_conditions TEXT,
    UNIQUE (
        lanes_or_medians,
        road_alignment,
        junction_type,
        road_surface_type,
        road_surface_conditions
    )
);

-- 3. Dimension: Vehicle characteristics
CREATE TABLE IF NOT EXISTS gold.dim_vehicle (
    vehicle_id SERIAL PRIMARY KEY,
    vehicle_type TEXT,
    vehicle_movement TEXT,
    vehicle_driver_relation TEXT,
    driving_experience TEXT,
    UNIQUE (
        vehicle_type,
        vehicle_movement,
        vehicle_driver_relation,
        driving_experience
    )
);

-- 4. Dimension: Accident time and conditions
CREATE TABLE IF NOT EXISTS gold.dim_time_conditions (
    time_id SERIAL PRIMARY KEY,
    accident_time TEXT,
    day_of_week TEXT,
    light_conditions TEXT,
    weather_conditions TEXT,
    UNIQUE (
        accident_time,
        day_of_week,
        light_conditions,
        weather_conditions
    )
);

-- 5. Fact: Accidents
CREATE TABLE IF NOT EXISTS gold.fact_accidents (
    accident_id BIGINT PRIMARY KEY,
    location_id INTEGER REFERENCES gold.dim_location(location_id),
    road_id INTEGER REFERENCES gold.dim_road(road_id),
    vehicle_id INTEGER REFERENCES gold.dim_vehicle(vehicle_id),
    time_id INTEGER REFERENCES gold.dim_time_conditions(time_id),

    number_of_vehicles INTEGER,
    number_of_casualties INTEGER,

    accident_severity TEXT,
    collision_type TEXT,
    cause_of_accident TEXT
);
