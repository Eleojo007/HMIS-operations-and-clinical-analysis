-- INSPECT DATASET

SELECT *
FROM billing_detail;

-- total rows 112402
-- total columns 5

-- creating staging table for cleaning

CREATE TABLE billing_detail_staging (
SELECT *
FROM billing_detail
);

SELECT *
FROM billing_detail_staging;

-- FIX FORMAT
-- cleaning extra white spaces

UPDATE billing_detail_staging
SET billing_detail_id = TRIM(billing_detail_id),
	charge_type = TRIM(charge_type),
    reference_id = TRIM(reference_id),
    amount = TRIM(amount),
    bill_id = TRIM(bill_id);

-- REMOVING DUPLICATES
-- checking for duplicates

WITH duplicateCTE AS (
	SELECT
    *,
    ROW_NUMBER() OVER(PARTITION BY billing_detail_id, charge_type, reference_id, amount, bill_id) AS row_rank
    FROM billing_detail_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- 0 duplicate rows

-- FIXING BLANK VALUES

SELECT
	COUNT(*) AS total_records,
    SUM(CASE
		WHEN billing_detail_id = '' THEN 1 ELSE 0 END
	) AS missing_billing_detail_id,
    SUM(CASE
		WHEN charge_type = '' THEN 1 ELSE 0 END
	) AS missing_chargetype,
    SUM(CASE
		WHEN reference_id = '' THEN 1 ELSE 0 END
	) AS missing_referenceid,
    SUM(CASE
		WHEN amount = '' THEN 1 ELSE 0 END
	) AS missing_amount,
    SUM(CASE
		WHEN bill_id = '' THEN 1 ELSE 0 END
	) AS missing_billid
FROM billing_detail_staging;

-- reference id has 67402 blank rows
-- other columns have 0 blank rows

-- convert blank rows in reference id to NULL 

UPDATE billing_detail_staging
SET reference_id = NULL
WHERE reference_id = '';

-- blank rows converted to NULL

-- CHANGE DATATYPES

ALTER TABLE billing_detail_staging
MODIFY COLUMN amount DECIMAL(10, 2);

DESCRIBE billing_detail_staging;

-- checking for spelling errors in columns

SELECT
	DISTINCT charge_type
FROM billing_detail_staging;

-- all values are correctly spelt

-- checking for duplicates one final time

WITH duplicateCTE AS (
	SELECT
    *,
    ROW_NUMBER() OVER(PARTITION BY billing_detail_id, charge_type, reference_id, amount, bill_id) AS row_rank
    FROM billing_detail_staging
)
SELECT *
FROM duplicateCTE
WHERE row_rank > 1;

-- 0 duplicate rows found

-- create clean table

CREATE TABLE billing_detail_clean (
SELECT *
FROM billing_detail_staging
);

-- FINAL INSPECTION

SELECT *
FROM billing_detail_clean;

-- DATA CLEANING REPORT
-- total rows before cleaning 112402
-- total rows after cleaning 112402
-- total columns before cleaning 5
-- total columns after cleaning 5
-- zero duplicate rows found
-- 67402 blank rows in reference id converted to NULL
