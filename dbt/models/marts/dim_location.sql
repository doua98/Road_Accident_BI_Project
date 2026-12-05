-- Gold dimension: accident locations
-- Preserves missing and malformed source values as explicit categories.

WITH locations AS (

    SELECT DISTINCT
        CASE
            WHEN accident_area IS NULL
                THEN 'Unknown / Not recorded'

            WHEN accident_area = 'Rural village areasOffice areas'
                THEN 'Unclassified / malformed source value'

            ELSE accident_area
        END AS accident_area

    FROM {{ ref('stg_accidents_clean') }}

)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY accident_area
    )::INTEGER AS location_id,

    accident_area

FROM locations