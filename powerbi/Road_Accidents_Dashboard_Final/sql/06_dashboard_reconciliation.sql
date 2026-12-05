-- =====================================================
-- ROAD ACCIDENTS BI PROJECT
-- DASHBOARD RECONCILIATION (read-only)
-- Run against: road_accidents_dw  (schema gold)
--
-- Every query below reproduces one KPI or one visual of
-- Road_Accidents_Dashboard_Final. Compare the results with
-- the dashboard after a refresh. This script only SELECTs.
-- =====================================================

-- 1. KPI cards  ------------------------------------------------
SELECT
    COUNT(*)                                                       AS total_accidents,
    SUM(number_of_casualties)                                      AS total_casualties,
    COUNT(*) FILTER (WHERE accident_severity = 'Fatal injury')     AS fatal_accidents,
    COUNT(*) FILTER (WHERE accident_severity = 'Serious Injury')   AS serious_injury_accidents,
    COUNT(*) FILTER (WHERE accident_severity = 'Slight Injury')    AS slight_injury_accidents,
    ROUND(AVG(number_of_casualties), 2)                            AS avg_casualties_per_accident
FROM gold.fact_accidents;

-- 2. Data-quality card: unknown / unclassified location ----------
SELECT
    COUNT(*) FILTER (WHERE l.accident_area IN (
        'Unknown', 'Unknown / Not recorded', 'Unclassified / malformed source value'
    ))                                                              AS unknown_or_unclassified_location,
    ROUND(100.0 * COUNT(*) FILTER (WHERE l.accident_area IN (
        'Unknown', 'Unknown / Not recorded', 'Unclassified / malformed source value'
    )) / COUNT(*), 1)                                               AS unknown_or_unclassified_pct
FROM gold.fact_accidents f
JOIN gold.dim_location l ON l.location_id = f.location_id;

-- 3. Accidents by location -------------------------------------
SELECT l.accident_area, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_location l ON l.location_id = f.location_id
GROUP BY l.accident_area
ORDER BY accidents DESC;

-- 4. Accidents by weekday (Monday -> Sunday) --------------------
SELECT t.day_of_week, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
GROUP BY t.day_of_week
ORDER BY ARRAY_POSITION(
    ARRAY['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'],
    t.day_of_week
);

-- 5. Accidents by hour of the day ---------------------------------
-- accident_time is TEXT ('H:MM:SS' or 'HH:MM:SS'); the hour is the part before the first ':'
SELECT LPAD(SPLIT_PART(t.accident_time, ':', 1), 2, '0') AS hour_of_day, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
GROUP BY 1
ORDER BY 1;

-- 6. Accidents by period of the day --------------------------------
SELECT
    CASE
        WHEN h < 6  THEN '1 Night (00-05)'
        WHEN h < 12 THEN '2 Morning (06-11)'
        WHEN h < 18 THEN '3 Afternoon (12-17)'
        ELSE             '4 Evening (18-23)'
    END AS period_of_day,
    COUNT(*) AS accidents
FROM (
    SELECT SPLIT_PART(t.accident_time, ':', 1)::INT AS h
    FROM gold.fact_accidents f
    JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
) x
GROUP BY 1
ORDER BY 1;

-- 7. Accidents by weather conditions --------------------------------
SELECT COALESCE(t.weather_conditions, 'Not recorded') AS weather_conditions, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
GROUP BY 1
ORDER BY accidents DESC;

-- 8. Accidents by light conditions ----------------------------------
SELECT COALESCE(t.light_conditions, 'Not recorded') AS light_conditions, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
GROUP BY 1
ORDER BY accidents DESC;

-- 9. Accidents by road surface type ---------------------------------
SELECT COALESCE(r.road_surface_type, 'Not recorded') AS road_surface_type, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_road r ON r.road_id = f.road_id
GROUP BY 1
ORDER BY accidents DESC;

-- 10. Accidents by vehicle type -------------------------------------
SELECT COALESCE(v.vehicle_type, 'Not recorded') AS vehicle_type, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_vehicle v ON v.vehicle_id = f.vehicle_id
GROUP BY 1
ORDER BY accidents DESC;

-- 11. Accidents by junction type ------------------------------------
SELECT COALESCE(r.junction_type, 'Not recorded') AS junction_type, COUNT(*) AS accidents
FROM gold.fact_accidents f
JOIN gold.dim_road r ON r.road_id = f.road_id
GROUP BY 1
ORDER BY accidents DESC;

-- 12. Severity mix (donut) --------------------------------------------
SELECT accident_severity, COUNT(*) AS accidents
FROM gold.fact_accidents
GROUP BY accident_severity
ORDER BY CASE accident_severity
            WHEN 'Fatal injury' THEN 1 WHEN 'Serious Injury' THEN 2 WHEN 'Slight Injury' THEN 3 ELSE 4 END;

-- 13. Slicer test scenarios -----------------------------------------------
-- Set the slicers exactly as written in the comment, then compare the KPI cards.
-- (a) Severity = Fatal injury
-- (b) Weather = Raining
-- (c) Vehicle type = Motorcycle
-- (d) Location = Residential areas AND Light = Darkness - lights lit
SELECT 'a: severity = Fatal injury' AS scenario,
       COUNT(*) AS accidents, SUM(number_of_casualties) AS casualties,
       COUNT(*) FILTER (WHERE accident_severity='Fatal injury')   AS fatal,
       COUNT(*) FILTER (WHERE accident_severity='Serious Injury') AS serious,
       COUNT(*) FILTER (WHERE accident_severity='Slight Injury')  AS slight
FROM gold.fact_accidents WHERE accident_severity = 'Fatal injury'
UNION ALL
SELECT 'b: weather = Raining', COUNT(*), SUM(f.number_of_casualties),
       COUNT(*) FILTER (WHERE f.accident_severity='Fatal injury'),
       COUNT(*) FILTER (WHERE f.accident_severity='Serious Injury'),
       COUNT(*) FILTER (WHERE f.accident_severity='Slight Injury')
FROM gold.fact_accidents f JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
WHERE t.weather_conditions = 'Raining'
UNION ALL
SELECT 'c: vehicle = Motorcycle', COUNT(*), SUM(f.number_of_casualties),
       COUNT(*) FILTER (WHERE f.accident_severity='Fatal injury'),
       COUNT(*) FILTER (WHERE f.accident_severity='Serious Injury'),
       COUNT(*) FILTER (WHERE f.accident_severity='Slight Injury')
FROM gold.fact_accidents f JOIN gold.dim_vehicle v ON v.vehicle_id = f.vehicle_id
WHERE v.vehicle_type = 'Motorcycle'
UNION ALL
SELECT 'd: Residential areas + Darkness - lights lit', COUNT(*), SUM(f.number_of_casualties),
       COUNT(*) FILTER (WHERE f.accident_severity='Fatal injury'),
       COUNT(*) FILTER (WHERE f.accident_severity='Serious Injury'),
       COUNT(*) FILTER (WHERE f.accident_severity='Slight Injury')
FROM gold.fact_accidents f
JOIN gold.dim_location l ON l.location_id = f.location_id
JOIN gold.dim_time_conditions t ON t.time_id = f.time_id
WHERE l.accident_area = 'Residential areas' AND t.light_conditions = 'Darkness - lights lit';
