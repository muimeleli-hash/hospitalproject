

---B. Clinical / operational questions
--6. Admission rate by severity

SELECT sev.severity, st.admission_status, COUNT(*) AS cnt,
       CAST(COUNT(*) AS FLOAT) / SUM(COUNT(*)) OVER (PARTITION BY sev.severity) AS pct
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_severity sev ON sev.severity_key = f.severity_key
JOIN dwh_hospital.dbo.dwh_dim_admission_status st ON st.admission_status_key = f.admission_status_key
GROUP BY sev.severity, st.admission_status
ORDER BY sev.severity, st.admission_status;

---7. Disease with most admitted patients

SELECT TOP 1 d.disease, COUNT(*) AS admitted_count
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_disease d ON d.disease_key = f.disease_key
JOIN dwh_hospital.dbo.dwh_dim_admission_status st ON st.admission_status_key = f.admission_status_key
WHERE st.admission_status = 'ADMITTED'
GROUP BY d.disease
ORDER BY admitted_count DESC;

---8. Busiest ward vs severity mix
SELECT w.ward, COUNT(*) AS admissions
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_ward w ON w.ward_key = f.ward_key
GROUP BY w.ward ORDER BY admissions DESC;

SELECT w.ward, sev.severity, COUNT(*) AS cnt
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_ward w ON w.ward_key = f.ward_key
JOIN dwh_hospital.dbo.dwh_dim_severity sev ON sev.severity_key = f.severity_key
GROUP BY w.ward, sev.severity
ORDER BY w.ward, cnt DESC;

---9. Average LOS by severity
SELECT sev.severity, AVG(CAST(f.length_of_stay_days AS FLOAT)) AS avg_los, COUNT(*) AS n
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_severity sev ON sev.severity_key = f.severity_key
WHERE f.length_of_stay_days > 0
GROUP BY sev.severity;

---10. Not-admitted despite high severity
SELECT sev.severity, st.admission_status, COUNT(*) AS admission_count
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_severity sev ON sev.severity_key = f.severity_key
JOIN dwh_hospital.dbo.dwh_dim_admission_status st ON st.admission_status_key = f.admission_status_key
GROUP BY sev.severity, st.admission_status
ORDER BY sev.severity, st.admission_status;
---11. Age distribution of admitted patients

SELECT
  CASE
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) < 18 THEN '0-17'
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) BETWEEN 18 AND 34 THEN '18-34'
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) BETWEEN 35 AND 54 THEN '35-54'
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) BETWEEN 55 AND 74 THEN '55-74'
    ELSE '75+'
  END AS age_band,
  COUNT(DISTINCT p.patient_id) AS admitted_patients
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_patient p ON p.patient_key = f.patient_key
JOIN dwh_hospital.dbo.dwh_dim_admission_status st ON st.admission_status_key = f.admission_status_key
WHERE st.admission_status = 'ADMITTED'
GROUP BY CASE
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) < 18 THEN '0-17'
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) BETWEEN 18 AND 34 THEN '18-34'
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) BETWEEN 35 AND 54 THEN '35-54'
    WHEN DATEDIFF(YEAR, p.date_of_birth, GETDATE()) BETWEEN 55 AND 74 THEN '55-74'
    ELSE '75+'
  END
ORDER BY age_ban