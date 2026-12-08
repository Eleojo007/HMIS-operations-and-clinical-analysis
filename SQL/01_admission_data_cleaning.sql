-- INSPECT DATASET

SELECT *
FROM admission;

-- total records 45000
-- total columns 10

-- create staging table for cleaning

CREATE TABLE admission_staging (
SELECT *
FROM admission
);

-- inspect staging table

SELECT *
FROM admission_staging;

-- FIX FORMAT
-- remove unwanted white space

UPDATE admission_staging
SET admission_id = TRIM(admission_id),
	admission_date = TRIM(admission_date),
    discharge_date = TRIM(discharge_date),
    admission_type = TRIM(admission_type),
    admission_status = TRIM(admission_status),
    patient_id = TRIM(patient_id),
    department_id = TRIM(department_id),
    ward_id = TRIM(ward_id),
    bed_id = TRIM(bed_id),
    disease_id = TRIM(disease_id);
    
-- 0 rows affected

-- REMOVING DUPLICATES
-- checking for duplicates

WITH duplicateCTE AS (
	SELECT 
		*,
        ROW_NUMBER() OVER(PARTITION BY admission_date, discharge_date, patient_id, disease_id, bed_id 
        ORDER BY admission_id) AS row_rank
    FROM admission_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- 0 duplicate rows

-- BLANK AND INVALID VALUES

SELECT
	COUNT(*) AS total_records,
	SUM(CASE
		WHEN admission_id IS NULL
        OR admission_id = '' THEN 1 ELSE 0 END
	) AS missing_admissionid,
    SUM(CASE
		WHEN admission_date IS NULL
        OR admission_date = '' THEN 1 ELSE 0 END
	) AS missing_admissiondate,
    SUM(CASE
		WHEN discharge_date IS NULL
        OR discharge_date = '' THEN 1 ELSE 0 END
	) AS missing_dischargedate,
    SUM(CASE
		WHEN admission_type IS NULL
        OR admission_type = '' THEN 1 ELSE 0 END
	) AS missing_admissiontype,
	SUM(CASE
		WHEN admission_status IS NULL
        OR admission_status = '' THEN 1 ELSE 0 END
	) AS missing_admissionstatus,
	SUM(CASE
		WHEN patient_id IS NULL
        OR patient_id = '' THEN 1 ELSE 0 END
	) AS missing_patientid,
    SUM(CASE
		WHEN department_id IS NULL
        OR department_id = '' THEN 1 ELSE 0 END
	) AS missing_departmentid,
    SUM(CASE
		WHEN ward_id IS NULL
        OR ward_id = '' THEN 1 ELSE 0 END
	) AS missing_wardid,
    SUM(CASE
		WHEN bed_id IS NULL
        OR bed_id = '' THEN 1 ELSE 0 END
	) AS missing_bedid,
    SUM(CASE
		WHEN disease_id IS NULL
        OR disease_id = '' THEN 1 ELSE 0 END
	) AS missing_diseaseid
FROM admission_staging;

-- 0 blanks or NULL rows

-- CHANGE DATATYPES

ALTER TABLE admission_staging
MODIFY COLUMN admission_date DATE,
MODIFY COLUMN discharge_date DATE;

DESCRIBE admission_staging;

-- CHECKING FOR INVALID VALUES

SELECT 
	COUNT(*) AS total_records,
    SUM(CASE 
		WHEN discharge_date < admission_date THEN 1 ELSE 0 END
	) AS invalid_date
FROM admission_staging;

-- 0 invalid dates

-- creating length of stay column (in days)

ALTER TABLE admission_staging
ADD COLUMN length_of_stay INT;

SELECT 
	*,
	DATEDIFF(discharge_date, admission_date) AS length_of_stay
FROM admission_staging;

UPDATE admission_staging
SET length_of_stay = DATEDIFF(discharge_date, admission_date);

-- length of stay column added

-- create column for readmission status

ALTER TABLE admission_staging
ADD COLUMN readmission_status VARCHAR(30);

UPDATE admission_staging a
JOIN (
    SELECT
        admission_id,
        LAG(admission_date) OVER (
            PARTITION BY patient_id
            ORDER BY admission_date, admission_id
        ) AS prev_admission_date
    FROM admission_staging
    WHERE admission_date IS NOT NULL
) prev_vis
    ON a.admission_id = prev_vis.admission_id
SET a.readmission_status = CASE
    WHEN a.admission_date IS NULL THEN 'Unknown Date'
    WHEN prev_vis.prev_admission_date IS NULL THEN 'First Admission'
    WHEN DATEDIFF(a.admission_date, prev_vis.prev_admission_date) <= 30 THEN 'Readmission (<= 30 Days)'
    ELSE 'Later Return (> 30 Days)'
END;

-- readmission status column created

-- create clean table

DROP TABLE IF EXISTS admission_clean;
CREATE TABLE admission_clean (
SELECT *
FROM admission_staging
);

-- FINAL INSPECTION

SELECT *
FROM admission_clean;

-- DATASET CLEANING REPORT
-- total rows before cleaning was 45000
-- total rows after cleaning is 45000
-- no duplicate rows found
-- total columns before cleaning was 10
-- total columns after cleaning is 12
-- column was created for length of stay in days
-- column was created for readmission status
