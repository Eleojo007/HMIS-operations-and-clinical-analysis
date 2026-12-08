-- EXPLORATORY AND BUSINESS ANALYSIS

-- Dataset report period

SELECT 
	MIN(admission_date) AS start_date,
    MAX(discharge_date) AS end_date
FROM admission_clean;

-- 1. Which departments and wards account for the highest share of admissions and longest lengths of stay, and where are repeat patient admissions concentrated?

-- Top Departments ranked by total admissions

SELECT 
	a.department_id,
    d.department_name,
    d.department_type,
	COUNT(*) AS total_admissions
FROM admission_clean a
JOIN department_clean d
	ON a.department_id = d.department_id
GROUP BY a.department_id, d.department_name, d.department_type
ORDER BY total_admissions DESC;

-- Top 10 wards ranked by total admissions

SELECT 
	a.ward_id,
    w.ward_name,
    w.ward_type,
    d.department_name,
	COUNT(*) AS total_admissions
FROM admission_clean a
JOIN ward_clean w
	ON a.ward_id = w.ward_id
JOIN department_clean d
	ON a.department_id = d.department_id
GROUP BY a.ward_id, w.ward_name, w.ward_type, d.department_name
ORDER BY total_admissions DESC
LIMIT 10;

-- Top departments ranked by length of stay

SELECT 
	a.department_id,
    d.department_name,
    d.department_type,
	ROUND(AVG(a.length_of_stay), 2) AS avg_los_days
FROM admission_clean a
JOIN department_clean d
	ON a.department_id = d.department_id
GROUP BY a.department_id, d.department_name, d.department_type
ORDER BY avg_los_days DESC;

-- Top 10 Wards by length of stay

SELECT 
	a.ward_id,
    w.ward_name,
    w.ward_type,
    d.department_name,
	ROUND(AVG(a.length_of_stay), 2) AS avg_los_days
FROM admission_clean a
JOIN ward_clean w
	ON a.ward_id = w.ward_id
JOIN department_clean d
	ON a.department_id = d.department_id
GROUP BY a.ward_id, w.ward_name, w.ward_type, d.department_name
ORDER BY avg_los_days DESC
LIMIT 10;

-- Top departments by readmission rate

WITH readmission_count AS (
	SELECT 
		a.department_id,
		d.department_name,
        d.department_type,
		COUNT(CASE
			WHEN a.readmission_status = 'Readmission (<= 30 Days)'
            AND a.admission_status = 'Discharged' THEN 1 END) AS total_readmissions,
		COUNT(CASE 
			WHEN a.admission_status = 'Discharged' THEN 1 END) AS total_eligible_discharges
	FROM admission_clean a
	JOIN department_clean d
		ON a.department_id = d.department_id
	GROUP BY a.department_id, d.department_name, d.department_type
)
SELECT 
	*,
    ROUND(
		100.0 * total_readmissions / NULLIF(total_eligible_discharges, 0), 2) AS readmission_rate
FROM readmission_count
ORDER BY readmission_rate DESC;

-- Top 10 wards by readmission rate

WITH readmission_count AS (
	SELECT 
		a.ward_id,
		w.ward_name,
        w.ward_type,
        d.department_name,
		COUNT(CASE
			WHEN a.readmission_status = 'Readmission (<= 30 Days)'
            AND a.admission_status = 'Discharged' THEN 1 END) AS total_readmissions,
		COUNT(CASE 
			WHEN a.admission_status = 'Discharged' THEN 1 END) AS total_eligible_discharges
	FROM admission_clean a
	JOIN ward_clean w
		ON a.ward_id = w.ward_id
	JOIN department_clean d
		ON a.department_id = d.department_id
	GROUP BY a.ward_id, w.ward_name, w.ward_type, d.department_name
)
SELECT 
	*,
    ROUND(
		100.0 * total_readmissions / NULLIF(total_eligible_discharges, 0), 2) AS readmission_rate
FROM readmission_count
ORDER BY readmission_rate DESC
LIMIT 10;

-- 2. How does billed revenue break down across departments and charge types, and which wards show the highest rates of pending or unpaid balances?

-- Total billed revenue by department

SELECT 
	d.department_id,
    d.department_name,
    d.department_type,
    SUM(b.total_amount) AS total_billed_revenue
FROM admission_clean a
JOIN billing_clean b
	ON a.admission_id = b.admission_id
JOIN department_clean d
	ON a.department_id = d.department_id
GROUP BY d.department_id, d.department_name, d.department_type
ORDER BY total_billed_revenue DESC;

-- Total billed revenue by charge type

SELECT 
    bd.charge_type,
    SUM(bd.amount) AS total_billed_revenue
FROM billing_detail_clean bd
GROUP BY bd.charge_type
ORDER BY total_billed_revenue DESC;

-- Top 10 wards with the highest pending payment rate

WITH payment_status_summary AS (
SELECT 
	w.ward_id,
    w.ward_name,
    w.ward_type,
    COUNT(CASE
		WHEN b.payment_status = 'Pending' THEN 1 END) AS total_pending_payment,
	COUNT(CASE
		WHEN b.payment_status = 'Paid' THEN 1 END) AS total_paid_payment,
	COUNT(payment_status) AS total_records
FROM admission_clean a
JOIN billing_clean b
	ON a.admission_id = b.admission_id
JOIN ward_clean w
	ON a.ward_id = w.ward_id
GROUP BY w.ward_id, w.ward_name, w.ward_type
)
SELECT 
	*,
    ROUND(100.0 * total_pending_payment / NULLIF(total_records, 0), 2) AS pending_rate,
    ROUND(100.0 * total_paid_payment / NULLIF(total_records, 0), 2) AS paid_rate
FROM payment_status_summary
ORDER BY pending_rate DESC
LIMIT 10;

-- Gap between insurance covered amount and patient payable amount with total billed amount

SELECT
	COUNT(*) AS total_records,
    COUNT(CASE 
		WHEN insurance_covered_amount + patient_payable_amount <> total_amount
        THEN 1 END) AS payment_gap
FROM billing_clean;

-- 3. Which diagnostic test categories and individual tests drive the highest order volume and standard cost across departments, and how does diagnostic intensity differ by length of stay?

-- Test categories by order volume across all departments

SELECT
    d.department_id,
    d.department_name,
    d.department_type,
    dt.test_category,
    COUNT(pd.admission_id) AS total_test_orders,
    ROUND(
        COUNT(pd.admission_id) * 100.0
        / NULLIF(SUM(COUNT(pd.admission_id)) OVER (PARTITION BY d.department_id), 0),
        2
    ) AS pct_of_dept_orders
FROM patient_diagnostic_clean pd
JOIN admission_clean a
    ON pd.admission_id = a.admission_id
JOIN diagnostic_test_clean dt
    ON pd.test_id = dt.test_id
JOIN department_clean d
    ON a.department_id = d.department_id
GROUP BY
    d.department_id,
    d.department_name,
    d.department_type,
    dt.test_category
ORDER BY
    d.department_name,
    total_test_orders DESC;

-- Individual Tests: Order Volume, Unit Cost & Total Standard Cost 

SELECT
    dt.test_id,
    dt.test_name,
    dt.test_category,
    dt.standard_cost AS unit_standard_cost,
    COUNT(pd.admission_id) AS total_test_orders,
    ROUND(dt.standard_cost * COUNT(pd.admission_id), 2) AS total_standard_cost
FROM diagnostic_test_clean dt
LEFT JOIN patient_diagnostic_clean pd
    ON dt.test_id = pd.test_id
GROUP BY
    dt.test_id,
    dt.test_name,
    dt.test_category,
    dt.standard_cost
ORDER BY
    total_standard_cost DESC,
    total_test_orders DESC;

-- Top 5 Tests per Department by Total Standard Cost (unit cost * order count)
    
WITH dept_test_metrics AS (
    SELECT
        d.department_id,
        d.department_name,
        dt.test_name,
        dt.test_category,
        dt.standard_cost AS unit_standard_cost,
        COUNT(pd.admission_id) AS total_test_orders,
        ROUND(dt.standard_cost * COUNT(pd.admission_id), 2) AS total_standard_cost,
        ROW_NUMBER() OVER (
            PARTITION BY d.department_id
            ORDER BY (dt.standard_cost * COUNT(pd.admission_id)) DESC, COUNT(pd.admission_id) DESC, dt.test_name
        ) AS cost_rank
    FROM patient_diagnostic_clean pd
    JOIN admission_clean a
        ON pd.admission_id = a.admission_id
    JOIN diagnostic_test_clean dt
        ON pd.test_id = dt.test_id
    JOIN department_clean d
        ON a.department_id = d.department_id
    GROUP BY
        d.department_id,
        d.department_name,
        dt.test_name,
        dt.test_category,
        dt.standard_cost
)
SELECT
    department_id,
    department_name,
    test_name,
    test_category,
    unit_standard_cost,
    total_test_orders,
    total_standard_cost,
    cost_rank
FROM dept_test_metrics
WHERE cost_rank <= 5
ORDER BY
    department_name,
    cost_rank;
    
-- Diagnostic Intensity by Length of Stay

WITH diag_per_admission AS (
    SELECT
        admission_id,
        COUNT(*) AS diagnostic_test_count
    FROM patient_diagnostic_clean
    GROUP BY admission_id
),
tiered_admissions AS (
    SELECT
        a.admission_id,
        CASE
            WHEN a.length_of_stay IS NULL THEN 'Unknown'
            WHEN a.length_of_stay = 0 THEN 'Same-Day (0 Days)'
            WHEN a.length_of_stay <= 3 THEN 'Short Stay (1-3 Days)'
            WHEN a.length_of_stay <= 7 THEN 'Medium Stay (4-7 Days)'
            ELSE 'Extended Stay (8+ Days)'
        END AS stay_tier,
        CASE
            WHEN COALESCE(d.diagnostic_test_count, 0) = 0 THEN '0 Tests'
            WHEN COALESCE(d.diagnostic_test_count, 0) <= 2 THEN '1-2 Tests'
            ELSE '3+ Tests'
        END AS diagnostic_intensity_tier
    FROM admission_clean a
    LEFT JOIN diag_per_admission d
        ON a.admission_id = d.admission_id
),
matrix_counts AS (
    SELECT
        stay_tier,
        diagnostic_intensity_tier,
        COUNT(*) AS admissions_count
    FROM tiered_admissions
    GROUP BY
        stay_tier,
        diagnostic_intensity_tier
)
SELECT
    stay_tier,
    diagnostic_intensity_tier,
    admissions_count,
    ROUND(
        admissions_count * 100.0
        / NULLIF(SUM(admissions_count) OVER (PARTITION BY stay_tier), 0),
        2
    ) AS pct_within_stay_tier
FROM matrix_counts
ORDER BY
    FIELD(stay_tier, 'Same-Day (0 Days)', 'Short Stay (1-3 Days)', 'Medium Stay (4-7 Days)', 'Extended Stay (8+ Days)', 'Unknown'),
    FIELD(diagnostic_intensity_tier, '0 Tests', '1-2 Tests', '3+ Tests');

-- 4. How have monthly and annual admission volumes, diagnostic orders, and billed revenues shifted over time, and where do seasonal peaks or slowdowns occur?

-- Change in admission volume for every month across dataset report period 

WITH monthly_total AS (
SELECT 
	DATE_FORMAT(admission_date, '%Y-%m') AS month_year,
    COUNT(*) AS total_admissions
FROM admission_clean
GROUP BY DATE_FORMAT(admission_date, '%Y-%m')
),
monthly_summary AS (
SELECT 
	month_year,
    total_admissions,
    LAG(total_admissions) OVER(ORDER BY month_year) AS previous_month_total,
    total_admissions - LAG(total_admissions) OVER(ORDER BY month_year) AS admission_change
FROM monthly_total
)
SELECT
	*,
    ROUND(
		100.0 * admission_change / NULLIF(previous_month_total, 0), 2) AS percent_change
FROM monthly_summary;

-- Top 10 months by the admission volume

SELECT 
	DATE_FORMAT(admission_date, '%Y-%m') AS month_year,
    COUNT(*) AS total_admissions
FROM admission_clean
GROUP BY DATE_FORMAT(admission_date, '%Y-%m')
ORDER BY total_admissions DESC
LIMIT 10;

-- Change in admission volume across years

WITH annual_total AS (
SELECT 
	YEAR(admission_date) AS years,
    COUNT(*) AS total_admissions
FROM admission_clean
GROUP BY YEAR(admission_date)
),
annual_summary AS (
SELECT 
	years,
    total_admissions,
    LAG(total_admissions) OVER(ORDER BY years) AS previous_annual_total,
    total_admissions - LAG(total_admissions) OVER(ORDER BY years) AS admission_change
FROM annual_total
)
SELECT
	*,
    ROUND(
		100.0 * admission_change / NULLIF(previous_annual_total, 0), 2) AS percent_change
FROM annual_summary;

-- Years ranked by admission volume from highest to lowest

SELECT 
	YEAR(admission_date) AS years,
    COUNT(*) AS total_admissions
FROM admission_clean
GROUP BY YEAR(admission_date)
ORDER BY total_admissions DESC;

-- Change in billed revenue across all months

WITH monthly_total AS (
SELECT 
	DATE_FORMAT(a.admission_date, '%Y-%m') AS month_year,
    SUM(b.total_amount) AS total_billing_revenue
FROM admission_clean a
JOIN billing_clean b
	ON a.admission_id = b.admission_id
GROUP BY DATE_FORMAT(a.admission_date, '%Y-%m')
),
monthly_summary AS (
SELECT 
	month_year,
    total_billing_revenue,
    LAG(total_billing_revenue) OVER(ORDER BY month_year) AS previous_month_total,
    total_billing_revenue - LAG(total_billing_revenue) OVER(ORDER BY month_year) AS revenue_change
FROM monthly_total
)
SELECT
	*,
    ROUND(
		100.0 * revenue_change / NULLIF(previous_month_total, 0), 2) AS percent_change
FROM monthly_summary;

-- Top 10 months by billed revenue

SELECT 
	DATE_FORMAT(a.admission_date, '%Y-%m') AS month_year,
    SUM(b.total_amount) AS total_billing_revenue
FROM admission_clean a
JOIN billing_clean b
	ON a.admission_id = b.admission_id
GROUP BY DATE_FORMAT(a.admission_date, '%Y-%m')
ORDER BY total_billing_revenue DESC
LIMIT 10;

-- Change in billed revenue across all years

WITH annual_total AS (
SELECT 
	YEAR(a.admission_date) AS years,
    SUM(b.total_amount) AS total_billing_revenue
FROM admission_clean a
JOIN billing_clean b
	ON a.admission_id = b.admission_id
GROUP BY YEAR(a.admission_date)
),
annual_summary AS (
SELECT 
	years,
    total_billing_revenue,
    LAG(total_billing_revenue) OVER(ORDER BY years) AS previous_annual_total,
    total_billing_revenue - LAG(total_billing_revenue) OVER(ORDER BY years) AS revenue_change
FROM annual_total
)
SELECT
	*,
    ROUND(
		100.0 * revenue_change / NULLIF(previous_annual_total, 0), 2) AS percent_change
FROM annual_summary;

-- Years ranked by total billed revenue

SELECT 
	YEAR(a.admission_date) AS years,
    SUM(b.total_amount) AS total_billed_revenue
FROM admission_clean a
JOIN billing_clean b
	ON a.admission_id = b.admission_id
GROUP BY YEAR(a.admission_date)
ORDER BY total_billed_revenue DESC;

-- Change in diagnostic orders across all months

WITH monthly_diag AS (
    SELECT 
        DATE_FORMAT(a.admission_date, '%Y-%m') AS month_year,
        COUNT(pd.admission_id) AS total_diagnostic_orders
    FROM patient_diagnostic_clean pd
    JOIN admission_clean a
        ON pd.admission_id = a.admission_id
    GROUP BY DATE_FORMAT(a.admission_date, '%Y-%m')
),
monthly_diag_summary AS (
    SELECT 
        month_year,
        total_diagnostic_orders,
        LAG(total_diagnostic_orders) OVER (ORDER BY month_year) AS previous_month_total,
        total_diagnostic_orders - LAG(total_diagnostic_orders) OVER (ORDER BY month_year) AS order_change
    FROM monthly_diag
)
SELECT 
    *,
    ROUND(100.0 * order_change / NULLIF(previous_month_total, 0), 2) AS percent_change
FROM monthly_diag_summary;

-- 5. Do extended hospital stays and higher diagnostic test counts correspond to higher total bills and elevated pending/unpaid payment rates?

WITH diag_per_admission AS (
    SELECT
        admission_id,
        COUNT(*) AS diagnostic_test_count
    FROM patient_diagnostic_clean
    GROUP BY admission_id
),
admission_enriched AS (
    SELECT
        a.admission_id,
        a.length_of_stay,
        CASE
            WHEN a.length_of_stay IS NULL THEN 'Unknown'
            WHEN a.length_of_stay = 0 THEN 'Same-Day (0 Days)'
            WHEN a.length_of_stay <= 3 THEN 'Short Stay (1-3 Days)'
            WHEN a.length_of_stay <= 7 THEN 'Medium Stay (4-7 Days)'
            ELSE 'Extended Stay (8+ Days)'
        END AS stay_tier,
        COALESCE(d.diagnostic_test_count, 0) AS test_count,
        CASE
            WHEN COALESCE(d.diagnostic_test_count, 0) = 0 THEN '0 Tests'
            WHEN COALESCE(d.diagnostic_test_count, 0) <= 2 THEN '1-2 Tests'
            ELSE '3+ Tests'
        END AS diagnostic_intensity_tier,
        b.total_amount,
        b.payment_status
    FROM admission_clean a
    LEFT JOIN diag_per_admission d
        ON a.admission_id = d.admission_id
    LEFT JOIN billing_clean b
        ON a.admission_id = b.admission_id
)
SELECT
    stay_tier,
    diagnostic_intensity_tier,
    COUNT(*) AS admissions_count,
    ROUND(AVG(total_amount), 2) AS avg_total_bill,
    ROUND(SUM(total_amount), 2) AS total_billed_amount,
    SUM(CASE WHEN payment_status = 'Pending' THEN 1 ELSE 0 END) AS pending_bills,
    ROUND(
        SUM(CASE WHEN payment_status = 'Pending' THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(payment_status), 0),
        2
    ) AS pending_payment_rate_pct
FROM admission_enriched
GROUP BY
    stay_tier,
    diagnostic_intensity_tier
ORDER BY
    FIELD(stay_tier, 'Same-Day (0 Days)', 'Short Stay (1-3 Days)', 'Medium Stay (4-7 Days)', 'Extended Stay (8+ Days)', 'Unknown'),
    FIELD(diagnostic_intensity_tier, '0 Tests', '1-2 Tests', '3+ Tests');
  
-- Pending payment rate across length of stay 
 
SELECT
    CASE
        WHEN a.length_of_stay IS NULL THEN 'Unknown'
        WHEN a.length_of_stay = 0 THEN 'Same-Day (0 Days)'
        WHEN a.length_of_stay <= 3 THEN 'Short Stay (1-3 Days)'
        WHEN a.length_of_stay <= 7 THEN 'Medium Stay (4-7 Days)'
        ELSE 'Extended Stay (8+ Days)'
    END AS stay_tier,
    COUNT(*) AS admissions_count,
    ROUND(AVG(b.total_amount), 2) AS avg_total_bill,
    ROUND(
        SUM(CASE WHEN b.payment_status = 'Pending' THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(b.payment_status), 0),
        2
    ) AS pending_payment_rate_pct
FROM admission_clean a
LEFT JOIN billing_clean b
    ON a.admission_id = b.admission_id
GROUP BY stay_tier;
