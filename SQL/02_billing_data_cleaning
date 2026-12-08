-- INSPECT DATA

SELECT *
FROM billing;

-- total rows 45000
-- total columns 8

-- create staging table for cleaning

CREATE TABLE billing_staging (
SELECT *
FROM billing
);

-- inspect staging table

SELECT *
FROM billing_staging;

-- FIX FORMAT
-- clean unwanted white space

UPDATE billing_staging
SET bill_id = TRIM(bill_id),
	bill_date = TRIM(bill_date),
    total_amount = TRIM(total_amount),
    insurance_covered_amount = TRIM(insurance_covered_amount),
    patient_payable_amount = TRIM(patient_payable_amount),
    payment_status = TRIM(payment_status),
    payment_mode = TRIM(payment_mode),
    admission_id = TRIM(admission_id);

-- 0 rows affected. No rows with extra white space

-- REMOVING DUPLICATES

WITH duplicateCTE AS (
	SELECT
		*,
        ROW_NUMBER() OVER(PARTITION BY bill_date, total_amount, payment_mode, admission_id
        ORDER BY bill_id) AS row_rank
    FROM billing_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- no duplicate rows

-- BLANKS AND NULLS

SELECT
	COUNT(*) AS total_records,
	SUM(CASE
		WHEN bill_id IS NULL
        OR bill_id = '' THEN 1 ELSE 0 END
	) AS missing_billid,
    SUM(CASE
		WHEN bill_date IS NULL
        OR bill_date = '' THEN 1 ELSE 0 END
	) AS missing_billdate,
    SUM(CASE
		WHEN total_amount IS NULL
        OR total_amount = '' THEN 1 ELSE 0 END
	) AS missing_totalamount,
    SUM(CASE
		WHEN insurance_covered_amount IS NULL
        OR insurance_covered_amount = '' THEN 1 ELSE 0 END
	) AS missing_insurancecovered,
	SUM(CASE
		WHEN patient_payable_amount IS NULL
        OR patient_payable_amount = '' THEN 1 ELSE 0 END
	) AS missing_patientpayable,
	SUM(CASE
		WHEN payment_status IS NULL
        OR payment_status = '' THEN 1 ELSE 0 END
	) AS missing_paymentstatus,
    SUM(CASE
		WHEN payment_mode IS NULL
        OR payment_mode = '' THEN 1 ELSE 0 END
	) AS missing_paymentmode,
    SUM(CASE
		WHEN admission_id IS NULL
        OR admission_id = '' THEN 1 ELSE 0 END
	) AS missing_admissionid
FROM billing_staging;

-- no columns had blanks or null values

-- CHANGE DATATYPES

ALTER TABLE billing_staging
MODIFY COLUMN bill_date DATE,
MODIFY COLUMN total_amount DECIMAL(10, 2),
MODIFY COLUMN insurance_covered_amount DECIMAL(10, 2),
MODIFY COLUMN patient_payable_amount DECIMAL(10, 2);

DESCRIBE billing_staging;

-- CHECKING FOR INVALID VALUES
-- checking if insurance and patient pay equal total amount

SELECT 
	COUNT(*) AS total_records,
    SUM(CASE
		WHEN insurance_covered_amount + patient_payable_amount <> total_amount THEN 1 ELSE 0 END
	) AS incorrect_total
FROM billing_staging;

-- all insurance payment and patient payment are equal to total amount

-- checking for spelling errors

SELECT 
	DISTINCT payment_status
FROM billing_staging;

SELECT 
	DISTINCT payment_mode
FROM billing_staging;

-- none found in payment status and payment mode 

-- create clean table

CREATE TABLE billing_clean (
SELECT *
FROM billing_staging
);

-- FINAL INSPECTION

SELECT *
FROM billing_clean;

-- CLEANING REPORT
-- total rows before cleaning was 45000
-- total rows after cleaning is 45000
-- total columns before cleaning was 8
-- total columns after cleaning is 8
-- no duplicate rows found
