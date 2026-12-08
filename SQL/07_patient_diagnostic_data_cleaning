-- INSPECT DATA

SELECT *
FROM patient_diagnostic;

-- total rows 63269
-- total columns 6

-- creating staging table

CREATE TABLE patient_diagnostic_staging (
SELECT *
FROM patient_diagnostic
);

SELECT *
FROM patient_diagnostic_staging;

-- FIX FORMAT
-- cleaning up extra white spaces

UPDATE patient_diagnostic_staging
SET patient_diagnostic_id = TRIM(patient_diagnostic_id),
	test_date = TRIM(test_date),
    result_status = TRIM(result_status),
    admission_id = TRIM(admission_id),
    test_id = TRIM(test_id),
    doctor_id = TRIM(doctor_id);
    
-- 0 white spaces found

-- REMOVING DUPLICATES

WITH dcte AS (
	SELECT
		*,
        ROW_NUMBER() OVER(PARTITION BY patient_diagnostic_id, test_date, result_status, admission_id, test_id, doctor_id) AS row_rank
	FROM patient_diagnostic_staging
)
SELECT *
FROM dcte
WHERE row_rank > 1;

-- 0 duplicate rows

-- CHECKING FOR BLANK ROWS

SELECT
	COUNT(*) AS total_records,
    SUM(CASE
		WHEN patient_diagnostic_id = '' THEN 1 ELSE 0 END
	) AS missing_patientdiagnosticid,
    SUM(CASE
		WHEN test_date = '' THEN 1 ELSE 0 END
	) AS missing_testdate,
    SUM(CASE
		WHEN result_status = '' THEN 1 ELSE 0 END
	) AS missing_resultstatus,
    SUM(CASE
		WHEN admission_id = '' THEN 1 ELSE 0 END
	) AS missing_admissionid,
    SUM(CASE
		WHEN test_id = '' THEN 1 ELSE 0 END
	) AS missing_testid,
    SUM(CASE
		WHEN doctor_id = '' THEN 1 ELSE 0 END
	) AS missing_doctorid
FROM patient_diagnostic_staging;

-- 0 blank rows

-- CHANGE DATATYPE 

ALTER TABLE patient_diagnostic_staging
MODIFY COLUMN test_date DATE;

DESCRIBE patient_diagnostic_staging;

-- CHECKING INVALID VALUES
-- checking for wrongly spelled values

SELECT
	DISTINCT (result_status) AS unique_status,
    COUNT(*) AS total_records
FROM patient_diagnostic_staging
GROUP BY unique_status;

-- no incorrect spelling found

-- create clean table

CREATE TABLE patient_diagnostic_clean (
SELECT *
FROM patient_diagnostic_staging
);

-- FINAL INSPECTION

SELECT *
FROM patient_diagnostic_clean;

-- FINAL REPORT
-- total rows before cleaning was 63269
-- total rows after cleaning is 63269
-- total columns before cleaning was 6
-- total columns after cleaning is 6
-- zero duplicates found
-- zero blank rows found
