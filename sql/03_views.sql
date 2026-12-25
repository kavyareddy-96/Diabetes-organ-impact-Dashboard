-- 03_views.sql
USE diabetes_dw;

DROP VIEW IF EXISTS vw_survey_person, vw_factor_status, vw_risk_lookup,
                    vw_patient_risk, vw_organ_status, vw_encounter_flags;

CREATE OR REPLACE VIEW vw_encounter_flags AS
SELECT e.*,
 (CONCAT_WS(',',diag_1,diag_2,diag_3) REGEXP '(^|,)250\\.7')            AS circ_flag,
 (CONCAT_WS(',',diag_1,diag_2,diag_3) REGEXP '(^|,)(250\\.4|585|586)')  AS kidney_flag,
 (CONCAT_WS(',',diag_1,diag_2,diag_3) REGEXP '(^|,)250\\.6')            AS nerve_flag,
 (CONCAT_WS(',',diag_1,diag_2,diag_3) REGEXP '(^|,)(41[0-4]|428)')      AS heart_flag
FROM fact_encounter e;

-- One row per encounter per organ: feeds the organ slicer
CREATE OR REPLACE VIEW vw_organ_status AS
SELECT encounter_id,1 AS organ_id,IF(circ_flag,2,1) AS condition_id FROM vw_encounter_flags
UNION ALL SELECT encounter_id,2,IF(kidney_flag,2,1) FROM vw_encounter_flags
UNION ALL SELECT encounter_id,3,IF(nerve_flag,2,1)  FROM vw_encounter_flags
UNION ALL SELECT encounter_id,4,IF(heart_flag,2,1)  FROM vw_encounter_flags;

-- Patient-level reporting view
CREATE OR REPLACE VIEW vw_patient_risk AS
SELECT f.*, (circ_flag+kidney_flag+nerve_flag+heart_flag) AS complication_count,
 CASE WHEN age_mid<40 THEN '<40' WHEN age_mid<60 THEN '40-59'
      WHEN age_mid<80 THEN '60-79' ELSE '80+' END AS age_group,
 CASE WHEN time_in_hospital<=3 THEN '1-3' WHEN time_in_hospital<=7 THEN '4-7'
      ELSE '8+' END AS stay_band
FROM vw_encounter_flags f;

-- Lookup behind the risk checker page (real observed rates)
CREATE OR REPLACE VIEW vw_risk_lookup AS
SELECT age_group, stay_band, a1c_result, COUNT(*) AS n, AVG(complication_count>0) AS rate
FROM vw_patient_risk GROUP BY age_group, stay_band, a1c_result;

-- Survey: one row per person per risk factor
CREATE OR REPLACE VIEW vw_factor_status AS
SELECT person_id, diabetes, 1 AS factor_id, IF(bmi>=30,2,1)        AS state_id FROM fact_survey
UNION ALL SELECT person_id, diabetes, 2, IF(phys_activity=0,2,1) FROM fact_survey
UNION ALL SELECT person_id, diabetes, 3, IF(high_bp=1,2,1)       FROM fact_survey
UNION ALL SELECT person_id, diabetes, 4, IF(high_chol=1,2,1)     FROM fact_survey
UNION ALL SELECT person_id, diabetes, 5, IF(smoker=1,2,1)        FROM fact_survey
UNION ALL SELECT person_id, diabetes, 6, IF(veggies=0,2,1)       FROM fact_survey;

-- Survey: one row per person with a BMI band (for the Prevention page chart)
CREATE OR REPLACE VIEW vw_survey_person AS
SELECT s.*,
 CASE WHEN bmi<18.5 THEN '1 Underweight' WHEN bmi<25 THEN '2 Normal'
      WHEN bmi<30 THEN '3 Overweight' ELSE '4 Obese' END AS bmi_band
FROM fact_survey s;