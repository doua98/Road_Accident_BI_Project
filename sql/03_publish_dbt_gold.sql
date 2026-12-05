-- Safely publish dbt results into the existing Gold fact table.
-- Existing Gold dimension IDs are preserved.

CREATE TEMP TABLE dbt_fact_publish
ON COMMIT DROP
AS
SELECT
    f.accident_id,

    gl.location_id,
    gr.road_id,
    gv.vehicle_id,
    gt.time_id,

    f.number_of_vehicles,
    f.number_of_casualties,
    f.accident_severity,
    f.collision_type,
    f.cause_of_accident

FROM dbt_gold_gold.fact_accidents f

LEFT JOIN dbt_gold_gold.dim_location dl
    ON f.location_id = dl.location_id
LEFT JOIN gold.dim_location gl
    ON gl.accident_area IS NOT DISTINCT FROM dl.accident_area

LEFT JOIN dbt_gold_gold.dim_road dr
    ON f.road_id = dr.road_id
LEFT JOIN gold.dim_road gr
    ON gr.lanes_or_medians IS NOT DISTINCT FROM dr.lanes_or_medians
    AND gr.road_alignment IS NOT DISTINCT FROM dr.road_alignment
    AND gr.junction_type IS NOT DISTINCT FROM dr.junction_type
    AND gr.road_surface_type IS NOT DISTINCT FROM dr.road_surface_type
    AND gr.road_surface_conditions IS NOT DISTINCT FROM dr.road_surface_conditions

LEFT JOIN dbt_gold_gold.dim_vehicle dv
    ON f.vehicle_id = dv.vehicle_id
LEFT JOIN gold.dim_vehicle gv
    ON gv.vehicle_type IS NOT DISTINCT FROM dv.vehicle_type
    AND gv.vehicle_movement IS NOT DISTINCT FROM dv.vehicle_movement
    AND gv.vehicle_driver_relation IS NOT DISTINCT FROM dv.vehicle_driver_relation
    AND gv.driving_experience IS NOT DISTINCT FROM dv.driving_experience

LEFT JOIN dbt_gold_gold.dim_time_conditions dt
    ON f.time_id = dt.time_id
LEFT JOIN gold.dim_time_conditions gt
    ON gt.accident_time IS NOT DISTINCT FROM dt.accident_time
    AND gt.day_of_week IS NOT DISTINCT FROM dt.day_of_week
    AND gt.light_conditions IS NOT DISTINCT FROM dt.light_conditions
    AND gt.weather_conditions IS NOT DISTINCT FROM dt.weather_conditions;


-- Validate everything before modifying the existing fact table.

DO $$
DECLARE
    silver_count BIGINT;
    dbt_count BIGINT;
    publish_count BIGINT;
    unique_count BIGINT;
    missing_links BIGINT;
BEGIN
    SELECT COUNT(*)
    INTO silver_count
    FROM silver.accidents_clean;

    SELECT COUNT(*)
    INTO dbt_count
    FROM dbt_gold_gold.fact_accidents;

    SELECT
        COUNT(*),
        COUNT(DISTINCT accident_id),
        COUNT(*) FILTER (
            WHERE accident_id IS NULL
               OR location_id IS NULL
               OR road_id IS NULL
               OR vehicle_id IS NULL
               OR time_id IS NULL
        )
    INTO publish_count, unique_count, missing_links
    FROM dbt_fact_publish;

    IF silver_count <> dbt_count THEN
        RAISE EXCEPTION
            'Silver count (%) does not match dbt count (%)',
            silver_count, dbt_count;
    END IF;

    IF dbt_count <> publish_count THEN
        RAISE EXCEPTION
            'dbt count (%) does not match publish count (%)',
            dbt_count, publish_count;
    END IF;

    IF publish_count <> unique_count THEN
        RAISE EXCEPTION
            'Duplicate or null accident IDs detected';
    END IF;

    IF missing_links <> 0 THEN
        RAISE EXCEPTION
            'Missing dimension mappings detected: %',
            missing_links;
    END IF;

    RAISE NOTICE
        'Pre-publication validation passed: % records',
        publish_count;
END $$;


-- Replace only fact rows. Never delete or recreate Gold dimensions.

DELETE FROM gold.fact_accidents;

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
FROM dbt_fact_publish;


-- Final validation before the transaction is committed.

DO $$
DECLARE
    expected_count BIGINT;
    actual_count BIGINT;
    unique_count BIGINT;
BEGIN
    SELECT COUNT(*) INTO expected_count
    FROM silver.accidents_clean;

    SELECT COUNT(*), COUNT(DISTINCT accident_id)
    INTO actual_count, unique_count
    FROM gold.fact_accidents;

    IF expected_count <> actual_count
       OR actual_count <> unique_count THEN
        RAISE EXCEPTION
            'Final Gold validation failed: expected %, actual %, unique %',
            expected_count, actual_count, unique_count;
    END IF;

    RAISE NOTICE
        'Gold publication successful: % records',
        actual_count;
END $$;
