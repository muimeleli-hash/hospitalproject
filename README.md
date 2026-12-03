# Hospital Admissions Data Warehouse

An end-to-end SQL Server data warehousing project that transforms hospital admission records into a clean, dimensional model for operational reporting and clinical analytics.

## Table of Contents

- [Project Overview](#project-overview)
- [Business Objectives](#business-objectives)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [Data Source](#data-source)
- [Data Model](#data-model)
- [Pipeline Design](#pipeline-design)
- [Data Quality and Transformation Rules](#data-quality-and-transformation-rules)
- [Business and Clinical Metrics](#business-and-clinical-metrics)
- [Setup and Execution](#setup-and-execution)
- [Validation and Verification](#validation-and-verification)
- [Technology Stack](#technology-stack)
- [Production Considerations](#production-considerations)
- [Known Limitations](#known-limitations)
- [Future Enhancements](#future-enhancements)
- [Contributing](#contributing)

## Project Overview

This project demonstrates an SQL Server-based extract, transform, and load (ETL) workflow for hospital admissions. It moves data through three logical layers:

1. **Bronze/Raw:** preserves source records for traceability.
2. **Silver/Staging and Clean:** casts, standardizes, cleans, and separates dimension and fact data.
3. **Gold/Warehouse:** stores validated records in a star schema for reporting.

The included SQL scripts create databases and tables, load data through stored procedures, deduplicate records, and calculate admission-related measures. Analytical queries answer questions related to disease prevalence, ward utilization, length of stay, patient age, severity, and admission status.

> This repository is a learning and portfolio project using sample data. It is not validated or approved for clinical decision-making or use with production patient information.

## Business Objectives

The project is designed to enable hospital teams to:

- Monitor admissions and ward capacity.
- Compare admission outcomes by severity.
- Identify diseases associated with the highest number of admissions.
- Measure average length of stay.
- Analyze admitted-patient age distribution.
- Identify high-severity records that were not admitted.
- Separate patient, disease, severity, status, ward, and date attributes into reusable dimensions.
- Apply consistent data-quality rules before analytical use.
- Verify that fact records are not duplicated in the warehouse.

## Architecture

```mermaid
flowchart LR
    A[CSV Source<br/>hospital_admissions_raw.csv] --> B[Bronze / Raw<br/>stg_hospital.dbo.hospital_admissions_raw]
    B --> C[Silver / Staging<br/>stg_dim_* and stg_fact_*]
    C --> D[Silver / Clean<br/>clean_dim_* and clean_fact_admission]
    D --> E[Gold / Warehouse<br/>dwh_dim_* and dwh_fact_admission]
    E --> F[SQL Analysis<br/>Operational and Clinical Metrics]
```

### Database Summary

| Database | Purpose |
|---|---|
| `stg_hospital` | Holds the raw landing table and the staged, cleaned, and intermediate data structures. |
| `dwh_hospital` | Holds the final enterprise star-schema tables used for analytics and reporting. |

## Repository Structure

```text
hospital/
├── README.md
├── raw_data/
│   └── hospital_admissions_raw.csv
├── sql_scripts/
│   ├── 0.1.browns.leyer/
│   │   ├── 0.1.createdatabase.sql
│   │   ├── 0.2.hospital_admissions_raw.sql
│   │   └── 0.3.dbo.hospital_admissions_raw.sql
│   ├── 2.0.silver.leyer/
│   │   ├── 1.1-1.6.dbo.sp_create_stg_dim_*.sql
│   │   └── 2.1-2.6.dbo.sp_load_stg_*.sql
│   ├── 2.2.silver.elt/
│   │   ├── 3.1-3.6.dbo.sp_create_clean_*.sql
│   │   └── 4.1-4.6.dbo.sp_load_clean_*.sql
│   └── 3.0.gold.leyer/
│       ├── 5.1-5.7.dbo.sp_create_dwh_*.sql
│       └── 6.1-6.7.dbo.sp_load_dwh_*.sql
├── Pipeline_design.md
└── analytical_&_business_metrics/
    ├── answer.Data_quality_&_deduplication.sql
    └── Clinical_operational_questions.sql
```

## Data Source

The source dataset is [raw_data/hospital_admissions_raw.csv](raw_data/hospital_admissions_raw.csv). It contains 11 source fields:

| Source Field | Description |
|---|---|
| `patient_id` | Business identifier for a patient. |
| `first_name` | Patient given name. |
| `surname` | Patient family name. |
| `national_id` | National or personal identifier supplied by the source. |
| `date_of_birth` | Patient birth date stored as source text. |
| `disease` | Diagnosed condition or disease. |
| `severity` | Severity classification, commonly high, medium, or low. |
| `admission_status` | Indicates whether the patient was admitted. |
| `ward` | Ward or care area associated with the admission. |
| `admission_date` | Date on which the admission occurred. |
| `discharge_date` | Date on which the patient was discharged, when applicable. |

The raw table uses `VARCHAR` columns so source values can be landed before type conversion. This allows invalid dates and inconsistent formats to be identified rather than silently rejected during ingestion.

## Data Model

The gold layer implements a fact-and-dimension star schema.

```mermaid
erDiagram
    DWH_FACT_ADMISSION {
        int admission_key PK
        int patient_key FK
        int disease_key FK
        int severity_key FK
        int admission_status_key FK
        int ward_key FK
        int admission_date_key FK
        int discharge_date_key FK
        int length_of_stay_days
        int admission_count
    }
    DWH_DIM_PATIENT {
        int patient_key PK
        varchar patient_id
        varchar first_name
        varchar surname
        varchar national_id
        date date_of_birth
    }
    DWH_DIM_DISEASE {
        int disease_key PK
        varchar disease
    }
    DWH_DIM_SEVERITY {
        int severity_key PK
        varchar severity
    }
    DWH_DIM_ADMISSION_STATUS {
        int admission_status_key PK
        varchar admission_status
    }
    DWH_DIM_WARD {
        int ward_key PK
        varchar ward
    }
    DWH_DIM_DATE {
        int date_key PK
        date full_date
        int day_number
        int month_number
        varchar month_name
        int quarter_number
        int year_number
        varchar day_name
    }

    DWH_FACT_ADMISSION }o--|| DWH_DIM_PATIENT : patient
    DWH_FACT_ADMISSION }o--|| DWH_DIM_DISEASE : disease
    DWH_FACT_ADMISSION }o--|| DWH_DIM_SEVERITY : severity
    DWH_FACT_ADMISSION }o--|| DWH_DIM_ADMISSION_STATUS : status
    DWH_FACT_ADMISSION }o--|| DWH_DIM_WARD : ward
    DWH_FACT_ADMISSION }o--|| DWH_DIM_DATE : admission_date
    DWH_FACT_ADMISSION }o--|| DWH_DIM_DATE : discharge_date
```

### Fact Table

`dwh_fact_admission` represents one processed admission fact for a patient. It includes foreign keys to the dimensions, calculated length of stay, and an admission count of `1` for additive metrics.

The fact-loading procedure deliberately joins records to the gold dimensions before insertion. Invalid or unrecognized source records are excluded when required dimension attributes cannot be resolved or a valid admission date is unavailable.

### Dimension Tables

| Dimension | Key | Main Attributes |
|---|---|---|
| Patient | `patient_key` | Patient ID, name, surname, national ID, date of birth |
| Disease | `disease_key` | Standardized disease name |
| Severity | `severity_key` | Standardized severity value |
| Admission Status | `admission_status_key` | Standardized admission status |
| Ward | `ward_key` | Standardized ward name |
| Date | `date_key` | Calendar attributes for admission and discharge dates |

## Pipeline Design

The pipeline follows a medallion-style design:

### 1. Bronze: Raw Ingestion

- Creates the `stg_hospital` and `dwh_hospital` databases.
- Creates `hospital_admissions_raw`.
- Lands source values into a text-preserving table.
- Keeps source values such as mixed casing and blanks for later standardization.

### 2. Silver: Staging

Stored procedures create and load staging dimension tables:

- `stg_dim_patient`
- `stg_dim_disease`
- `stg_dim_severity`
- `stg_dim_admission_status`
- `stg_dim_ward`
- `stg_fact_hospital_admissions`

At this stage, relevant values are trimmed and date values are cast with `TRY_CAST`. Invalid dates become `NULL` instead of terminating the load.

### 3. Silver: Clean

The clean procedures create and load:

- `clean_dim_patient`
- `clean_dim_disease`
- `clean_dim_severity`
- `clean_dim_admission_status`
- `clean_dim_ward`
- `clean_fact_admission`

Cleaning includes:

- Trimming leading and trailing whitespace.
- Uppercasing dimension text values.
- Replacing missing categorical values with `UNKNOWN`.
- Replacing missing patient attributes with controlled defaults.
- Converting valid date text to `DATE` values.
- Calculating length of stay only when both dates are valid and discharge is not before admission.
- Applying `NOT EXISTS` checks to reduce duplicate loading.

### 4. Gold: Warehouse

Gold procedures create and load the final dimension and fact tables. The date dimension is generated for a configurable date range, from `1900-01-01` through `2030-12-31` in the current implementation.

The fact loader calculates an integer date key using `YYYYMMDD` and an integer surrogate-key join to the date dimension. It also protects against duplicate fact records based on patient, disease, and admission date.

## Data Quality and Transformation Rules

The project applies the following rules:

- Source text is trimmed before matching or deduplication.
- Blank identifiers and categorical values are converted to `UNKNOWN`.
- Dimension values are standardized to uppercase.
- Dates are converted with `TRY_CAST` to prevent a bad source value from stopping the pipeline.
- Duplicate staging records are removed with `SELECT DISTINCT`.
- Missing discharge dates are represented as `NULL` in the clean fact and `0` length of stay in the final fact.
- A length of stay is calculated only for a valid admission/discharge pair.
- Fact loads check for existing patient, disease, and admission-date combinations.
- Basic SQL checks confirm raw, staged, and fact row counts.

Additional data-quality guidance is documented in [Pipeline_design.md](Pipeline_design.md), including batch traceability, missing-date handling, patient identity conflicts, automation, and production controls.

## Business and Clinical Metrics

The analytical SQL is organized into operational and data-quality categories.

### Admission and Ward Analysis

- Admission-rate percentage by severity and status.
- Disease with the highest number of admitted patients.
- Most active ward.
- Severity mix by ward.
- Average length of stay by severity.
- High-severity records that were not admitted.
- Admitted-patient age distribution.

### Data-Quality Checks

- Raw-row versus fact-row counts.
- Duplicate `(patient_id, admission_date)` pairs in the raw table.
- Duplicate patient/admission-date combinations after warehouse loading.

The SQL statements are available in:

- [analytical_&_business_metrics/Clinical_operational_questions.sql](analytical_&_business_metrics/Clinical_operational_questions.sql)
- [analytical_&_business_metrics/answer.Data_quality_&_deduplication.sql](analytical_&_business_metrics/answer.Data_quality_&_deduplication.sql)

## Setup and Execution

### Prerequisites

- Microsoft SQL Server
- SQL Server Management Studio (SSMS), Azure Data Studio, or another SQL client
- Permission to create databases and stored procedures
- The sample CSV available in the local project environment

### 1. Create the Databases

Run:

```text
sql_scripts/0.1.browns.leyer/0.1.createdatabase.sql
```

This creates `stg_hospital` and `dwh_hospital` when they do not already exist.

### 2. Create the Raw Table

Choose the raw-table script appropriate for the environment and run it:

```text
sql_scripts/0.1.browns.leyer/0.2.hospital_admissions_raw.sql
sql_scripts/0.1.browns.leyer/0.3.dbo.hospital_admissions_raw.sql
```

Load [raw_data/hospital_admissions_raw.csv](raw_data/hospital_admissions_raw.csv) into `stg_hospital.dbo.hospital_admissions_raw` using SQL Server Import and Export, `BULK INSERT`, Azure Data Studio import, or SSIS.

### 3. Create Staging Objects

Run all stored-procedure creation scripts in `2.0.silver.leyer` that begin with `1.*`, followed by all matching load procedures that begin with `2.*`.

The general execution order is:

1. Create staging dimension and fact tables.
2. Load staging dimensions.
3. Load the staging fact.

### 4. Create Clean Objects

Run all stored-procedure creation scripts in `2.2.silver.elt` that begin with `3.*`, followed by all clean load procedures that begin with `4.*`.

Load dimensions before the fact table.

### 5. Create and Load the Warehouse

Run all creation procedures in `3.0.gold.leyer` that begin with `5.*`, followed by all load procedures that begin with `6.*`.

Recommended warehouse load order:

1. Patient dimension
2. Disease dimension
3. Severity dimension
4. Admission-status dimension
5. Ward dimension
6. Date dimension
7. Admission fact

### 6. Execute Analysis

Run the queries in [analytical_&_business_metrics/Clinical_operational_questions.sql](analytical_&_business_metrics/Clinical_operational_questions.sql) and [analytical_&_business_metrics/answer.Data_quality_&_deduplication.sql](analytical_&_business_metrics/answer.Data_quality_&_deduplication.sql).

## Validation and Verification

Use these baseline checks before analytical use:

```sql
SELECT COUNT(*) AS raw_rows
FROM stg_hospital.dbo.hospital_admissions_raw;

SELECT COUNT(*) AS fact_rows
FROM dwh_hospital.dbo.dwh_fact_admission;

SELECT p.patient_id,
       f.admission_date_key,
       COUNT(*) AS duplicate_count
FROM dwh_hospital.dbo.dwh_fact_admission AS f
INNER JOIN dwh_hospital.dbo.dwh_dim_patient AS p
    ON p.patient_key = f.patient_key
GROUP BY p.patient_id, f.admission_date_key
HAVING COUNT(*) > 1;
```

The fact loading logic should prevent the duplicate query above from returning records when the same patient, disease, and admission date are loaded again.

## Technology Stack

- Microsoft SQL Server
- Transact-SQL
- Stored procedures
- SQL Server star-schema modeling
- CSV source data
- SSMS or Azure Data Studio
- Markdown and Mermaid architecture documentation

## Production Considerations

Before adapting this project for real or sensitive patient data, the following controls should be implemented:

- **Identity validation:** validate conflicts between `patient_id` and `national_id` instead of silently merging records.
- **Quarantine workflow:** hold invalid or conflicting records for review rather than applying guessed transformations.
- **Data protection:** add encryption, masking, tokenization, TLS, and least-privilege access.
- **Compliance:** complete organizational review for applicable healthcare, privacy, and retention requirements.
- **Audit lineage:** track source file, batch ID, load time, affected row count, rejected row count, and process status.
- **Orchestration:** use SQL Server Agent or a modern orchestrator such as Azure Data Factory or Airflow.
- **Idempotency:** make reruns safe and explicitly verifiable by batch.
- **Data validation:** validate discharge dates, birth dates, IDs, expected cardinality, and source volume.
- **Monitoring:** alert on failures and anomalous file sizes or row counts.
- **Slowly changing dimensions:** define whether patient corrections overwrite or preserve historical values.
- **Testing:** use synthetic datasets containing duplicates, invalid dates, missing values, and identity conflicts.

The pipeline-design notes in [Pipeline_design.md](Pipeline_design.md) provide more detail on automation and privacy considerations.

## Known Limitations

- The current implementation is optimized for a demonstration dataset, not production scale.
- Some raw and clean fields use sentinel values such as `UNKNOWN` or `1900-01-01`.
- Date parsing depends on SQL Server conversion behavior and can be affected by source formatting and locale.
- The raw layer does not include batch IDs or file lineage.
- Fact deduplication is based on a limited set of business fields.
- Identity-conflict records are not isolated in a quarantine table.
- Patient dimensions do not implement full slowly changing dimension behavior.
- The scripts do not currently include a complete orchestration or scheduling framework.
- Stored-procedure and table naming is not fully consistent across every stage.
- The project does not include automated testing or continuous integration.

## Future Enhancements

- Introduce batch and audit tables.
- Add incremental loading and change detection.
- Implement CDC or Change Data Capture.
- Build a quarantine process for invalid identities and dates.
- Add SCD Type 1 and/or SCD Type 2 patient dimensions.
- Use surrogate keys consistently throughout staging and clean facts.
- Add referential-integrity validation before warehouse promotion.
- Parameterize database names and date ranges.
- Add automated tests for transformations and deduplication.
- Add orchestration and automated retry behavior.
- Deploy through SQL projects or migration tooling.
- Add BI dashboards for admissions, ward utilization, and length of stay.

## Contributing

1. Create a focused branch for each change.
2. Preserve the Bronze → Silver → Gold execution order.
3. Add or update SQL verification queries for behavioral changes.
4. Test transformations with missing, duplicate, and malformed values.
5. Keep documentation synchronized with schema and procedure changes.
6. Do not add real patient data or secrets to the repository.
