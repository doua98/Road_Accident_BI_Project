
-- Add a clearly identified category for malformed source values
INSERT INTO gold.dim_location (accident_area)
VALUES ('Unclassified / malformed source value')
ON CONFLICT (accident_area) DO NOTHING;

-- Update only the 20 affected accident records
UPDATE gold.fact_accidents f
SET location_id = l.location_id
FROM silver.accidents_clean s
CROSS JOIN gold.dim_location l
WHERE f.accident_id = s.accident_id
  AND s."Area_accident_occured" = 'Rural village areasOffice areas'
  AND l.accident_area = 'Unclassified / malformed source value';
