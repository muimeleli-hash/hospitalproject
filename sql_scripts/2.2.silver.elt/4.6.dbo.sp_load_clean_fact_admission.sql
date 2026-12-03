CREATE OR ALTER PROCEDURE dbo.sp_load_clean_fact_admission
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO dbo.clean_fact_admission
    (
        patient_id,
        disease_id,
        severity_id,
        admission_status_id,
        ward_id,
        admission_date,
        discharge_date,
        length_of_stay,
        admission_count
    )

    SELECT

        ISNULL(
            NULLIF(LTRIM(RTRIM(f.patient_id)), ''),
            'UNKNOWN'
        ) AS patient_id,

        d.disease_id,
        s.severity_id,
        ast.admission_status_id,
        w.ward_id,
        f.admission_date,
        f.discharge_date,

        CASE
            WHEN f.admission_date IS NOT NULL
             AND f.discharge_date IS NOT NULL
             AND f.discharge_date >= f.admission_date

            THEN DATEDIFF(
                DAY,
                f.admission_date,
                f.discharge_date
            )

            ELSE NULL
        END AS length_of_stay,

        1 AS admission_count

    FROM dbo.stg_fact_admission f

    LEFT JOIN dbo.clean_dim_disease d
        ON d.disease =
           UPPER(
               ISNULL(
                   NULLIF(LTRIM(RTRIM(f.disease)), ''),
                   'UNKNOWN'
               )
           )

    LEFT JOIN dbo.clean_dim_severity s
        ON s.severity =
           UPPER(
               ISNULL(
                   NULLIF(LTRIM(RTRIM(f.severity)), ''),
                   'UNKNOWN'
               )
           )

    LEFT JOIN dbo.clean_dim_admission_status ast
        ON ast.admission_status =
           UPPER(
               ISNULL(
                   NULLIF(LTRIM(RTRIM(f.admission_status)), ''),
                   'UNKNOWN'
               )
           )

    LEFT JOIN dbo.clean_dim_ward w
        ON w.ward =
           UPPER(
               ISNULL(
                   NULLIF(LTRIM(RTRIM(f.ward)), ''),
                   'UNKNOWN'
               )
           )

    WHERE f.admission_date IS NOT NULL

      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.clean_fact_admission cf

          WHERE cf.patient_id =
                ISNULL(
                    NULLIF(LTRIM(RTRIM(f.patient_id)), ''),
                    'UNKNOWN'
                )

            AND cf.admission_date =
                f.admission_date
      );

END;
GO