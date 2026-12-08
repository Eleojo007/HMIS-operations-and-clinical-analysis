## Project Overview

This end-to-end healthcare operations and clinical analytics project examines inpatient admissions, ward capacity, diagnostic utilization, and billing performance using a multi-table Hospital Management Information System (HMIS) dataset. 

The workflow covers raw data ingestion and standardization in **MySQL Workbench**, exploratory and business-driven SQL analysis across **8 relational tables**, and interactive executive storytelling in **Tableau** across three focused dashboards.

### Business Objectives

The analysis is structured around five core operational and financial questions:
1. **Patient Volume, Length of Stay & Readmissions:** Which departments and wards handle the highest admission volumes, longest inpatient stays, and highest readmission rates?
2. **Revenue & Payment Collection Risk:** How is total billed revenue distributed across departments and charge types, and which wards experience the highest pending payment rates?
3. **Diagnostic Utilization & Test Economics:** How do diagnostic test volumes, category mixes, and unit standard costs vary across departments and inpatient stay lengths?
4. **Longitudinal & Seasonal Trends (2020–2026):** How have monthly and annual admission volumes, billing revenues, and diagnostic orders shifted over time?
5. **Stay Duration, Diagnostic Intensity & Billing Impact:** Does length of stay or diagnostic test intensity significantly increase average patient bills or pending payment rates?


## Dataset Information

**Source:** Kaggle

**Dataset:** Hospital Management Information System (HMIS)

**Dataset Reporting Period:** January 1, 2020 - January 12, 2026

This dataset represents a synthetic but realistic Hospital Management Information System (HMIS) designed for healthcare analytics, dashboards, and operational insights. The Dataset contains 20 files but only 8 were used to answer the questions in this project.

## Tools and Technologies

- **MySQL:** Data cleaning, transformation, data quality checks, and exploratory data analysis.
- **Tableau Public:** Data visualization and interactive dashboard development.
- **Microsoft Excel / Google Sheets:** Supporting data inspection and validation.
- **GitHub:** Project documentation and portfolio presentation.

## Technical Workflow

### 1. Database Ingestion & Staging (MySQL Workbench)
* Created a dedicated relational schema (`hmis_db`) to house all 8 raw Hospital Management Information System (HMIS) CSV tables.
* Loaded raw CSV extracts into staging tables using `LOAD DATA INFILE` to preserve original source values before applying transformations.

### 2. Data Cleaning & Standardization (SQL)
* Organized data preparation into modular, table-level cleaning scripts (`sql/cleaning/`) to maintain readability and reproducibility across all 8 tables:
  * **Datatype Casting:** Converted raw text dates and timestamps into native `DATE` / `DATETIME` types using `STR_TO_DATE`, and cast numeric fields (amounts, unit costs, IDs) to proper `DECIMAL` and `INT` formats.
  * **String & Contact Normalization:** Standardized inconsistent text casing/whitespace and cleaned malformed phone numbers using regular expressions (`REGEXP_REPLACE`).
  * **Feature Engineering:** Derived in patient `length_of_stay` in days (`DATEDIFF`) and categorized admissions into structured clinical tiers (`Same-Day`, `Short Stay`, `Medium Stay`, `Extended Stay`, and diagnostic intensity tiers).
  * **Integrity & Deduplication Checks:** Audited primary/foreign keys, handled null/missing records, and removed duplicate entries prior to building final `*_clean` tables.

### 3. Exploratory & Business Analysis (SQL)
* Built modular analytical queries (`sql/analysis/`) answering five core operational and financial questions using multi-table `JOIN`s, Common Table Expressions (CTEs), conditional aggregations (`CASE WHEN`), and window functions (`LAG`, running/month-over-month percent change).
* Exported clean, pre-aggregated summary datasets for visualization to prevent many-to-many join duplication across admissions, diagnostic orders, and billing records.

### 4. Data Visualization & Dashboard Design (Tableau Public)
* Connected pre-aggregated CSV outputs as independent data sources within a single Tableau workbook to ensure accurate metric rollups.
* Curated 23 exploratory views down to 14 high-impact visualizations organized across three executive dashboards:
  1. **Patient Volume, Length of Stay & Readmissions**
  2. **Diagnostic Utilization & Test Economics**
  3. **Revenue, Billing & Payment Risk**
* Hidden intermediate worksheet tabs and arranged dashboard tabs first for a clean, self-explanatory viewer experience.

## Key Findings & Operational Insights

### 1. Patient Volume, Stay Duration & Readmissions
* **Department Admission Concentration:** **Surgery** leads all departments in inpatient volume (`10,125` admissions), followed by **Emergency** (`8,777`), **Pediatrics** (`8,438`), and **Internal Medicine** (`7,695`), while **ICU** handles the lowest overall volume (`4,040`).
* **ICU Length-of-Stay Bottlenecks:** ICU wards record nearly double the average inpatient stay (`9.33–10.04` days across ICU Wards 1–4) compared to general specialty wards (`4.73–4.79` days), making ICU bed turnover the primary driver of inpatient capacity pressure.
* **Tightly Clustered Readmission Rates:** Readmission rates remain relatively low and consistent across top wards (`2.29%–2.95%`), led by **Internal Medicine Ward 3** (`2.95%`) and **Surgery Ward 2** (`2.55%`).

### 2. Diagnostic Utilization & Test Economics
* **Departmental Testing Demand:** Diagnostic test order volume scales proportionally with departmental admission volume, led by **Surgery** and **Emergency**, with **Pathology** orders consistently outpacing **Radiology** orders across every department.
* **High-Cost vs. High-Volume Tests:** Among the 9 core diagnostic tests, **CT Scan Brain**, **Kidney Function Test**, and **Complete Blood Count** carry the highest unit standard costs (`~$4K–$5K`), whereas **Liver Function Test**, **X-Ray Chest**, and **Ultrasound Abdomen** operate at lower unit costs (`<$2K`) with comparable order volumes (`~7K` orders).
* **Consistent Diagnostic Intensity Across Stay Tiers:** The distribution of diagnostic testing (`0 Tests`, `1–2 Tests`, `3+ Tests`) remains virtually identical across **Short Stay** (`1–3` days), **Medium Stay** (`4–7` days), and **Extended Stay** (`8+` days)—with `~46.4%` of patients in every tier receiving `1–2` tests and `~23.2%–23.8%` receiving `3+` tests.

### 3. Revenue, Billing & Payment Risk
* **Top-Line Revenue Drivers:** Total billed revenue mirrors patient volume rankings, led by **Surgery** (`$377.22M`), **Emergency** (`$329.74M`), and **Pediatrics** (`$315.71M`), with **ICU** generating `$149.43M`.
* **Systemic Pending Payment Backlog:** Pending payment rates exceed **50%** across all top wards (`51.10%–52.79%`), led by **Pediatrics Ward 5** (`52.79%`) and **Internal Medicine Ward 3** (`52.62%`).
* **Stay Duration & Billing Invariance:** Average patient bills (`$37,304.82–$37,592.71`) and pending payment rates (`50.14%–50.54%`) remain flat across short, medium, and extended stay tiers, indicating that billing exposure and collection bottlenecks are systemic rather than isolated to long-stay cases.

### 4. Longitudinal Volatility (2020–2026)
* **Recurring Monthly Swings:** Monthly admission volume, diagnostic orders, and total billing revenue move in sync, exhibiting sharp recurring month-over-month spikes (up to `+24%` to `+31%`) and contractions (`-14%` to `-19%`) rather than steady linear growth.


## Tableau Dashboards

### 1. Patient Volume, Stay Duration & Readmissions

- Top 10 Wards by Readmission Rate
- Top 10 Wards by Length of Stay
- Change in Monthly Admission Volume
- Departments Ranked by Total Admission

![Patient_Volume_Length_of_Stay_&_Readmissions](Dashboard_Images/01_Patient_Volume_Length_of_Stay_&_Readmissions.png)

### 2. Diagnostic Utilization & Test Economics

- Test Category Order Volume Across All Departments
- Diagnostic Test Volume vs. Unit Standard Cost
- Diagnostic Intensity by Length of Stay
- Change in Diagnostic Orders Across All Months

![Diagnostic_Utilization_&_Test_Economics](Dashboard_Images/02_Diagnostic_Utilization_&_Test_Economics.png)

### 3. Revenue, Billing & Payment Risk

- Change in Monthly Total Billing Revenue
- Total Billing Revenue Across All Departments
- Top 10 Wards Ranked by Highest Pending Payment Rate
- Admissions, Average Bill & Pending Payment Rate by Length of Stay

![Revenue_Billing_&_Payment_Risk](Dashboard_Images/03_Revenue_Billing_&_Payment_Risk.png)


---

## Business Recommendations

1. **Optimize ICU Discharge & Step-Down Pathways:** Because ICU wards average `~9.7` inpatient days—nearly twice that of standard wards—implementing structured step-down transfer protocols to general medical/surgical wards can free critical-care bed capacity.
2. **Audit Revenue Cycle & Claims Follow-Up:** With pending payment rates consistently sitting above `50%` across wards and stay tiers, hospital finance teams should audit insurance pre-authorization, billing submission delays, and discharge settlement workflows rather than focusing solely on extended-stay accounts.
3. **Align Staffing & Diagnostic Inventory with Seasonal Peaks:** Leveraging historical month-over-month volatility patterns in admissions and diagnostic orders can help department heads schedule clinical staff and manage high-cost reagent/imaging capacity ahead of recurring demand surges.

---

## Repository Structure

```text
HMIS-Healthcare-Analytics/
├── README.md
├── Dashboard_Images/
│   ├── 01_Patient_Volume_Length_of_Stay_&_Trends.png
│   ├── 02_Diagnostic_Utilization_&_Test Economics.png
│   └── 03_Revenue_Billing_&_Payment_Risk.png
├── SQL/
│      ├── 01_admission_data_cleaning.sql
│      ├── 02_billing_data_cleaning.sql
│      ├── 03_billing_detail_data_cleaning.sql
│      ├── 04_deparment_data_cleaning.sql
│      ├── 05_diagnostics_test_data_cleaning.sql
│      ├── 06_patient_data_cleaning.sql
│      ├── 07_patient_diagnostics_data_cleaning.sql
│      └── 08_ward_data_cleaning.sql
│      └── Exploratory_and_Business_Analysis.sql
└── Tableau/
    └── HMIS_Healthcare_Analysis.twbx
