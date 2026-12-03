# Hospital Admissions Pipeline Design

## 1. Purpose

This document explains how hospital admission data moves from a CSV file to the SQL Server data warehouse and how the pipeline should be operated.

The pipeline has four main stages:

1. **Ingest** source data into the raw table.
2. **Stage** dimensions and facts.
3. **Clean** and validate the data.
4. **Load** the star schema in the warehouse.

The purpose of the pipeline is to produce consistent data that can be used for hospital operational reports, including admissions, ward activity, disease trends, severity, and length of stay.

---

## 2. Simple Pipeline Overview

```mermaid
flowchart LR
    A[CSV file] --> B[Bronze: Raw table]
    B --> C[Silver: Staging tables]
    C --> D[Silver: Clean tables]
    D --> E[Gold: Dimension tables]
    D --> F[Gold: Admission fact table]
    E --> F
    F --> G[Reports and SQL analysis]
```

### What Each Stage Does

| Stage | Database | Purpose |
|---|---|---|
| Bronze / Raw | `stg_hospital` | Receives source data with minimal transformation |
| Silver / Staging | `stg_hospital` | Creates structured staging tables and performs basic casting |
| Silver / Clean | `stg_hospital` | Standardizes values and applies initial quality rules |
| Gold / Warehouse | `dwh_hospital` | Creates the final star schema used for reporting |

---

## 3. Pipeline Flow

### Step 1: Prepare the Source

The source file is:

```text
raw_data/hospital_admissions_raw.csv
```

The CSV contains patient, disease, severity, admission, and ward information. The file is loaded into:

```text
stg_hospital.dbo.hospital_admissions_raw
```

The raw table should preserve source values. Data types should remain text-based during ingestion so that invalid dates or unexpected values can be detected instead of stopping the load.

### Step 2: Run the Raw/Database Setup

Run the database setup scripts first:

1. `0.1.createdatabase.sql`
2. `0.2.hospital_admissions_raw.sql`
3. `0.3.dbo.hospital_admissions_raw.sql`

These scripts create:

- The `stg_hospital` database
- The `dwh_hospital` database
- The raw hospital admissions table

### Step 3: Load Staging Tables

Create staging objects before running staging load procedures.

First run scripts beginning with `1.*` in:

```text
sql_scripts/2.0.silver.leyer/
```

Then run scripts beginning with `2.*` in the same folder.

The staging layer creates:

| Table | Description |
|---|---|
| `stg_dim_patient` | Patient attributes |
| `stg_dim_disease` | Disease values |
| `stg_dim_severity` | Severity values |
| `stg_dim_admission_status` | Admission-status values |
| `stg_dim_ward` | Ward values |
| `stg_fact_hospital_admissions` | Admission fact values |

Staging procedures:

- Remove leading and trailing spaces.
- Use `TRY_CAST` for date values.
- Return `NULL` for dates that cannot be converted.
- Use `SELECT DISTINCT` where possible.
- Prevent some duplicate combinations from being inserted.

### Step 4: Clean the Data

Create the clean objects from scripts beginning with `3.*`, then load them using scripts beginning with `4.*`:

```text
sql_scripts/2.2.silver.elt/
```

The clean layer contains:

| Table | Description |
|---|---|
| `clean_dim_patient` | Clean patient dimension |
| `clean_dim_disease` | Clean disease dimension |
| `clean_dim_severity` | Clean severity dimension |
| `clean_dim_admission_status` | Clean admission-status dimension |
| `clean_dim_ward` | Clean ward dimension |
| `clean_fact_admission` | Clean admission fact |

The clean procedures:

- Remove extra spaces.
- Convert text dimensions to uppercase.
- Replace blank dimension values with `UNKNOWN`.
- Replace missing patient values with `UNKNOWN`.
- Calculate length of stay.
- Keep discharge dates as `NULL` when no discharge date is available.
- Avoid loading known duplicate patient and admission-date combinations.

### Step 5: Load the Gold Data Warehouse

Create the warehouse objects from scripts beginning with `5.*`, then load them using scripts beginning with `6.*`:

```text
sql_scripts/3.0.gold.leyer/
```

Load dimensions before the fact table:

1. `dwh_dim_patient`
2. `dwh_dim_disease`
3. `dwh_dim_severity`
4. `dwh_dim_admission_status`
5. `dwh_dim_ward`
6. `dwh_dim_date`
7. `dwh_fact_admission`

The fact table contains surrogate keys that connect to each dimension. It also contains:

- Length of stay in days
- Admission count
- Admission date key
- Discharge date key

The date key uses an `YYYYMMDD` integer format.

---

## 4. Recommended Execution Order

Run the pipeline in this order:

```text
1. Create databases
2. Create and load the raw table
3. Create staging tables
4. Load staging tables
5. Create clean tables
6. Load clean tables
7. Create warehouse tables
8. Load warehouse dimensions
9. Load the warehouse fact table
10. Run verification queries
11. Run analytical queries
```

Running the pipeline out of order can cause missing-table or missing-key errors. For example, dimensions must exist before the fact table can join to them.

---

## 5. Data Quality Rules

The current pipeline includes basic data-quality handling.

| Rule | Current Behavior |
|---|---|
| Leading/trailing spaces | Removed with `LTRIM` and `RTRIM` |
| Blank categories | Replaced with `UNKNOWN` |
| Text casing | Converted to uppercase in clean dimensions |
| Invalid dates | Converted to `NULL` using `TRY_CAST` |
| Missing discharge date | Stored as `NULL`; length of stay is `0` in the gold fact |
| Duplicate facts | Avoided with `NOT EXISTS` checks |
| Discharge before admission | Clean fact sets length of stay to `NULL` |

Before promotion to the warehouse, a production pipeline should also check:

- Admission date is present.
- Admission date is valid.
- Discharge date is not before admission date.
- Date of birth is plausible.
- Patient, national ID, and date-of-birth relationships are consistent.
- Required dimensions exist.
- Fact row counts are within expected limits.
- The same source file is not loaded twice.

---

## 6. Duplicate and Identity Checks

The current fact-load check is designed to prevent a repeat of the same patient, disease, and admission date.

Before warehouse loading, verify duplicates with:

```sql
SELECT
    patient_id,
    admission_date,
    COUNT(*) AS duplicate_count
FROM stg_hospital.dbo.hospital_admissions_raw
GROUP BY patient_id, admission_date
HAVING COUNT(*) > 1;
```

Identity conflicts require more care. For example:

- One national ID linked to more than one patient ID.
- One patient ID linked to more than one national ID.

Do not automatically merge these records. They may represent an identity correction, a registration error, or two different people. These records should be placed in a review or quarantine table and handled by an authorized data steward.

Example conflict check:

```sql
SELECT
    national_id,
    COUNT(DISTINCT patient_id) AS patient_id_count
FROM stg_hospital.dbo.stg_dim_patient
WHERE national_id IS NOT NULL
GROUP BY national_id
HAVING COUNT(DISTINCT patient_id) > 1;
```

---

## 7. Pipeline Automation

For manual use, the SQL scripts can be run in sequence. For repeated loads, the pipeline should be automated.

A SQL Server environment can use:

- SQL Server Agent jobs
- Stored-procedure steps in one orchestrated job
- A control table to track batches
- Alerts for failed or incomplete loads

A larger or cloud-based environment can use:

- Azure Data Factory
- Apache Airflow
- A scheduled database integration process

### Recommended Automated Steps

1. Detect that a source file is complete.
2. Create a new batch ID.
3. Copy the file into the raw table.
4. Run staging procedures.
5. Run clean procedures.
6. Run validation checks.
7. Load warehouse dimensions.
8. Load the warehouse fact table.
9. Verify row counts and duplicate checks.
10. Write the batch result to an audit table.
11. Mark the run as successful or failed.

Do not trigger processing only because the CSV file has appeared. A file writer may still be updating it. Use an atomic file rename or a `.done` marker file to indicate that writing is complete.

---

## 8. Idempotency and Audit

The pipeline should be safe to run more than once for the same source file.

The current procedures use `NOT EXISTS` guards. This is useful for preventing some duplicates, but a production pipeline should also maintain batch information.

Recommended control fields:

| Field | Example |
|---|---|
| `batch_id` | Unique run identifier |
| `source_file_name` | `hospital_admissions_2026-12-03.csv` |
| `load_timestamp` | Date and time of processing |
| `source_row_count` | Rows read from the source |
| `accepted_row_count` | Rows promoted to the warehouse |
| `rejected_row_count` | Rows held for review or excluded |
| `status` | Running, successful, or failed |
| `error_message` | Failure details, if applicable |

Batch control helps answer:

- When was the data loaded?
- Which source file supplied a record?
- Was a batch rerun?
- Which rows were rejected?
- How many rows were successfully loaded?

---

## 9. Validation Before Promotion

Run validation checks after cleaning and before loading the fact table.

Minimum checks:

```sql
-- Invalid admission dates
SELECT *
FROM stg_hospital.dbo.clean_fact_admission
WHERE admission_date IS NULL;

-- Discharge before admission
SELECT *
FROM stg_hospital.dbo.clean_fact_admission
WHERE discharge_date IS NOT NULL
  AND discharge_date < admission_date;

-- Duplicate patient/admission-date records
SELECT
    patient_id,
    admission_date,
    COUNT(*) AS duplicate_count
FROM stg_hospital.dbo.clean_fact_admission
GROUP BY patient_id, admission_date
HAVING COUNT(*) > 1;
```

Also compare counts:

```sql
SELECT COUNT(*) AS raw_rows
FROM stg_hospital.dbo.hospital_admissions_raw;

SELECT COUNT(*) AS warehouse_fact_rows
FROM dwh_hospital.dbo.dwh_fact_admission;
```

A successful validation should not be judged by equal counts alone. Invalid and duplicate records may legitimately be removed. Record the number of source rows, accepted rows, rejected rows, and loaded rows instead.

---

## 10. Production Data Protection

This repository uses sample data and is not ready for real patient records.

Before production use:

- Obtain legal and compliance approval.
- Encrypt sensitive data at rest and in transit.
- Use least-privilege database access.
- Protect direct access to patient dimensions.
- Add audit logging for sensitive queries.
- Implement row-level or column-level security where appropriate.
- Create a retention and deletion process.
- Never return real patient names or national IDs in shared reports unless explicitly required.

Patient fields such as national ID and date of birth are sensitive. For most reporting, a de-identified or aggregated view is safer.

---

## 11. Known Improvements

The current pipeline is suitable for learning and demonstration, but the following improvements should be added for a production design:

1. Add batch and source-lineage tables.
2. Add a quarantine table for invalid records.
3. Detect cross-field identity conflicts.
4. Implement an incremental loading strategy.
5. Define Slowly Changing Dimension behavior for patient corrections.
6. Store `NULL` instead of invented sentinel values for missing clinical fields.
7. Validate date and identifier formats.
8. Add automated tests for invalid dates, duplicates, and missing values.
9. Add orchestration, retry, and alerting.
10. Separate the reporting layer from raw patient-identifying data.

---

## 12. Summary

The pipeline is structured as:

```text
CSV
  -> Raw table
  -> Staging dimensions and fact
  -> Clean dimensions and fact
  -> Warehouse dimensions and fact
  -> SQL reports
```

Each stage has a specific responsibility. Keeping the layers separate makes it easier to identify bad source data, repeat transformations, verify outputs, and maintain the pipeline as new data quality requirements are introduced.
