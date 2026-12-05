
-- =====================================================
-- ROAD ACCIDENTS BI PROJECT
-- GOLD DATA QUALITY VALIDATION
-- =====================================================

-- 1. Total number of accident records
SELECT
    'Total accidents' AS validation,
    COUNT(*) AS result
FROM gold.fact_accidents;


-- 2. Check duplicate accident IDs
SELECT
    'Duplicate accident IDs' AS validation,
    COUNT(*) AS result
FROM (
    SELECT accident_id
    FROM gold.fact_accidents
    GROUP BY accident_id
    HAVING COUNT(*) > 1
) duplicates;


-- 3. Check missing dimension relationships
SELECT
    'Missing dimension relationships' AS validation,
    COUNT(*) AS result
FROM gold.fact_accidents
WHERE location_id IS NULL
   OR road_id IS NULL
   OR vehicle_id IS NULL
   OR time_id IS NULL;


-- 4. Check missing accident severity
SELECT
    'Missing accident severity' AS validation,
    COUNT(*) AS result
FROM gold.fact_accidents
WHERE accident_severity IS NULL;


-- 5. Accident distribution by severity
SELECT
    accident_severity,
    COUNT(*) AS total_accidents
FROM gold.fact_accidents
GROUP BY accident_severity
ORDER BY total_accidents DESC;


-- 6. Accident distribution by location
SELECT
    l.accident_area,
    COUNT(*) AS total_accidents
FROM gold.fact_accidents f
JOIN gold.dim_location l
    ON f.location_id = l.location_id
GROUP BY l.accident_area
ORDER BY total_accidents DESC;


-- 7. Check fact table measures
SELECT
    COUNT(*) FILTER (
        WHERE number_of_vehicles IS NULL
    ) AS missing_vehicle_counts,

    COUNT(*) FILTER (
        WHERE number_of_casualties IS NULL
    ) AS missing_casualty_counts,

    COUNT(*) FILTER (
        WHERE number_of_vehicles <= 0
    ) AS invalid_vehicle_counts,

    COUNT(*) FILTER (
        WHERE number_of_casualties <= 0
    ) AS invalid_casualty_counts

FROM gold.fact_accidents;
