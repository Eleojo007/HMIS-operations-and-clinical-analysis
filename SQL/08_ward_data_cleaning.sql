-- INSPECT DATA

SELECT *
FROM ward;

-- total rows 27
-- total columns 5

-- create staging table

CREATE TABLE ward_staging (
SELECT *
FROM ward
);

SELECT *
FROM ward_staging;

-- Remove exra white spaces

UPDATE ward_staging
SET ward_id = TRIM(ward_id),
	ward_name = TRIM(ward_name),
    ward_type = TRIM(ward_type),
    total_beds = TRIM(total_beds),
    department_id = TRIM(department_id);
    
-- no extra white spaces found

WITH dcte AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(PARTITION BY ward_id, ward_name, ward_type, total_beds, department_id) AS row_rank 
	FROM ward_staging
)
SELECT *
FROM dcte
WHERE row_rank > 1;

ALTER TABLE ward_staging
MODIFY COLUMN total_beds INT;

-- 0 duplicate rows found

-- 0 blank rows found

-- zero spelling mistakes

-- create clean table

DROP TABLE IF EXISTS ward_clean;
CREATE TABLE ward_clean (
SELECT *
FROM ward_staging
);

SELECT *
FROM ward_clean;

-- FINAL REPORT
-- total rows before cleaning was 27
-- total rows after cleaning is 27
-- total columns before cleaning was 5
-- total columns after cleaning is 5
-- zero duplicate rows
-- xero blank rows
