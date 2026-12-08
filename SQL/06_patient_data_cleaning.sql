-- INSPECT DATA

SELECT *
FROM patient;

-- total rows 30000
-- total columns 6

-- create staging table for cleaning

CREATE TABLE patient_staging (
SELECT *
FROM patient
);

SELECT *
FROM patient_staging;

-- FIX FORMAT
-- cleaning extra white spaces

UPDATE patient_staging
SET patient_id = TRIM(patient_id),
	gender = TRIM(gender),
    date_of_birth = TRIM(date_of_birth),
    blood_group = TRIM(blood_group),
    city = TRIM(city),
    contact_number = TRIM(contact_number);
    
-- 0 white spaces

-- REMOVING DUPLICATES
-- checking for duplicates

WITH duplicateCTE AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(PARTITION BY patient_id, gender, date_of_birth, blood_group, city, contact_number) AS row_rank
	FROM patient_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1; 

-- 0 duplicate rows found

-- BLANK ROWS

SELECT
	COUNT(*) AS total_records,
    SUM(CASE
		WHEN patient_id = '' THEN 1 ELSE 0 END
	) AS missing_patientid,
    SUM(CASE
		WHEN gender = '' THEN 1 ELSE 0 END
	) AS missing_gender,
    SUM(CASE
		WHEN date_of_birth = '' THEN 1 ELSE 0 END
	) AS missing_dateofbirth,
    SUM(CASE
		WHEN blood_group = '' THEN 1 ELSE 0 END
	) AS missing_bloodgroup,
    SUM(CASE
		WHEN city = '' THEN 1 ELSE 0 END
	) AS missing_city,
    SUM(CASE
		WHEN contact_number = '' THEN 1 ELSE 0 END
	) AS missing_contactnumber
FROM patient_staging;

-- 0 blank rows in the table

-- CHANGE DATATYPE 

ALTER TABLE patient_staging
MODIFY COLUMN date_of_birth DATE;

DESCRIBE patient_staging;

-- FIXING INVALID ROWS/ERRORS

SELECT
	contact_number
FROM patient_staging;

-- contact number contains wrong number formats

SELECT
    contact_number AS raw_number,
    CASE
        WHEN LENGTH(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')) = 11
             AND LEFT(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 1) = '1'
            THEN SUBSTRING(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 2)
        WHEN LENGTH(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')) = 13
             AND LEFT(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 3) = '001'
            THEN SUBSTRING(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 4)
        ELSE REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')
    END AS normalized_10_digit
FROM patient_staging;

-- checking query 

WITH cleaned AS (
    SELECT
        contact_number,
        CASE
            WHEN LENGTH(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')) = 11
                 AND LEFT(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 1) = '1'
                THEN SUBSTRING(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 2)
            WHEN LENGTH(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')) = 13
                 AND LEFT(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 3) = '001'
                THEN SUBSTRING(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 4)
            ELSE REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')
        END AS clean_num
    FROM patient_staging
)
SELECT
    CHAR_LENGTH(clean_num) AS num_length,
    COUNT(*) AS row_count
FROM cleaned
GROUP BY CHAR_LENGTH(clean_num)
ORDER BY num_length;

-- implement changes

UPDATE patient_staging
SET contact_number = CASE
        WHEN LENGTH(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')) = 11
             AND LEFT(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 1) = '1'
            THEN SUBSTRING(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 2)
        WHEN LENGTH(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')) = 13
             AND LEFT(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 3) = '001'
            THEN SUBSTRING(REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', ''), 4)
        ELSE REGEXP_REPLACE(SUBSTRING_INDEX(LOWER(contact_number), 'x', 1), '[^0-9]', '')
    END;

-- 27535 rows changed

-- format number

SELECT 
	contact_number,
	CONCAT(
    SUBSTRING(contact_number, 1, 3), '-',
    SUBSTRING(contact_number, 4, 3), '-',
    SUBSTRING(contact_number, 7, 4)
	) AS formatted
FROM patient_staging;

UPDATE patient_staging
SET contact_number = CONCAT(
    SUBSTRING(contact_number, 1, 3), '-',
    SUBSTRING(contact_number, 4, 3), '-',
    SUBSTRING(contact_number, 7, 4)
	);

-- contact_number format fixed

-- checking other columns for spelling errors/ invalid values

SELECT
	DISTINCT(gender) AS unique_gender,
    COUNT(*) AS total_record
FROM patient_staging
GROUP BY unique_gender;

SELECT *
FROM patient_staging
WHERE gender = 'Other';

-- 604 rows contain Other for gender
-- this will be left untouched as it represents people who identify as other genders 

SELECT
	DISTINCT(blood_group) AS unique_blood_group,
    COUNT(*) AS total_record
FROM patient_staging
GROUP BY unique_blood_group;

-- no wrongly spelled values in blood group

-- checking for duplicates one last time

WITH duplicateCTE AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(PARTITION BY patient_id, gender, date_of_birth, blood_group, city, contact_number) AS row_rank
	FROM patient_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1; 

-- no duplicate rows found
 
 -- create clean table

CREATE TABLE patient_clean (
SELECT *
FROM patient_staging
);
 
-- FINAL INSPECTION
 
SELECT *
FROM patient_clean;

-- FINAL REPORT
-- total rows before cleaning was 30000
-- total rows after cleaning is 30000
-- total columns before cleaning was 6
-- total rows after cleaning is 6
-- zero duplicate rows found
-- zero blank rows found
-- 27535 rows of contact_number corrected

