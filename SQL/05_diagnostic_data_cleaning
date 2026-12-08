-- INSPECT DATA

SELECT *
FROM diagnostic_test;

-- total rows 9
-- total columns 5

-- create staging table

CREATE TABLE diagnostic_test_staging (
SELECT *
FROM diagnostic_test
);

SELECT *
FROM diagnostic_test_staging;

-- FIX FORMAT
-- clean extra white spaces

UPDATE diagnostic_test_staging
SET test_id = TRIM(test_id),
	test_name = TRIM(test_name),
    test_category = TRIM(test_category),
    standard_cost = TRIM(standard_cost),
    department_id = TRIM(department_id);

-- no extra white spaces found

-- REMOVING DUPLICATES
-- checking

WITH duplicateCTE AS (
	SELECT
		*,
        ROW_NUMBER() OVER(PARTITION BY test_id, test_name, test_category, standard_cost, department_id) AS row_rank
	FROM diagnostic_test_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- 0 duplicate rows

-- 0 blank rows

-- CHANGE DATATYPE

ALTER TABLE diagnostic_test_staging
MODIFY COLUMN standard_cost DECIMAL(10, 2);

DESCRIBE diagnostic_test_staging;

-- create clean table

CREATE TABLE diagnostic_test_clean (
SELECT *
FROM diagnostic_test_staging
);

-- FINAL INSPECT

SELECT *
FROM diagnostic_test_clean;

-- FINAL REPORT
-- rows before cleaning was 9
-- rows after cleaning is 9
-- columns before cleaning was 5
-- columns after cleaning is 5
-- zero duplicate rows found
-- zero blank rows found
