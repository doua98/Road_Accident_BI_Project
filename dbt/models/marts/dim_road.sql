-- Gold dimension: road characteristics
-- One row for each distinct combination of road attributes.

WITH roads AS (

    SELECT DISTINCT
        lanes_or_medians,
        road_alignment,
        junction_type,
        road_surface_type,
        road_surface_conditions

    FROM {{ ref('stg_accidents_clean') }}

)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            lanes_or_medians NULLS FIRST,
            road_alignment NULLS FIRST,
            junction_type NULLS FIRST,
            road_surface_type NULLS FIRST,
            road_surface_conditions NULLS FIRST
    )::INTEGER AS road_id,

    lanes_or_medians,
    road_alignment,
    junction_type,
    road_surface_type,
    road_surface_conditions

FROM roads