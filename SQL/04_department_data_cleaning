-- INSPECT DATASET

SELECT *
FROM department;

-- total rows 11
-- total columns 5 

-- create staging table

CREATE TABLE department_staging (
SELECT *
FROM department
);

SELECT *
FROM department_staging;

-- FIX FORMAT
-- clean extra white spaces

UPDATE department_staging
SET department_id = TRIM(department_id),
	department_name = TRIM(department_name),
    department_type = TRIM(department_type),
    floor_number = TRIM(floor_number),
    `status` = TRIM(`status`);
    
-- CHECKING FOR DUPLICATES

WITH cte AS (
	SELECT
		*,
        ROW_NUMBER() OVER(PARTITION BY department_id, department_name, department_type, floor_number, `status`) AS row_rank
	FROM department_staging
)
SELECT *
FROM cte
WHERE row_rank > 1;

-- 0 duplicate rows

-- 0 extra white spaces

-- 0 blank rows
-- dataset is complete

-- create clean table

CREATE TABLE department_clean (
SELECT *
FROM department_staging
);

SELECT *
FROM department_clean

-- CLEANING REPORT
-- rows before cleaning 11
-- rows after cleaning 11
-- columns before cleaning 5 
-- columns after cleaning 5
-- zero duplicate rows found
-- zero blanks rows found 

