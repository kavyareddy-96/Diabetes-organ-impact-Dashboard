-- 2_clean_load.sql
USE diabetes_dw;
SET SQL_SAFE_UPDATES = 0;   -- Workbench blocks bulk updates and deletes otherwise

-- A) Hospital: remove deaths/hospice, keep one encounter per patient
INSERT INTO fact_encounter
 (encounter_id, patient_nbr, race, gender, age_bracket, age_mid, time_in_hospital,
  num_medications, number_diagnoses, a1c_result, diag_1, diag_2, diag_3, readmitted)
WITH ok AS (
  SELECT * FROM stg_encounter
  WHERE discharge_disposition_id NOT IN ('11','13','14','19','20','21')
    AND gender IN ('Male','Female')),
first_enc AS (
  SELECT patient_nbr, MIN(CAST(encounter_id AS UNSIGNED)) AS enc FROM ok GROUP BY patient_nbr)
SELECT CAST(o.encounter_id AS UNSIGNED), CAST(o.patient_nbr AS UNSIGNED),
  COALESCE(NULLIF(o.race,''),'Unknown'), o.gender, o.age,
  CAST(SUBSTRING_INDEX(SUBSTRING(o.age,2),'-',1) AS UNSIGNED)+5,
  CAST(o.time_in_hospital AS UNSIGNED), CAST(o.num_medications AS UNSIGNED),
  CAST(o.number_diagnoses AS UNSIGNED), COALESCE(NULLIF(o.A1Cresult,''),'Not tested'),
  COALESCE(NULLIF(o.diag_1,''),''), COALESCE(NULLIF(o.diag_2,''),''),
  COALESCE(NULLIF(o.diag_3,''),''), o.readmitted
FROM ok o JOIN first_enc f ON CAST(o.encounter_id AS UNSIGNED)=f.enc;
SELECT COUNT(*) AS after_cleaning FROM fact_encounter;

-- B) Hold back about 5% for the live feed, then reset timestamps
INSERT INTO replay_pool SELECT * FROM fact_encounter WHERE MOD(encounter_id,20)=0;
DELETE FROM fact_encounter WHERE MOD(encounter_id,20)=0;
UPDATE fact_encounter SET loaded_at = '2000-01-01 00:00:00';
SELECT (SELECT COUNT(*) FROM fact_encounter) AS main_rows,
       (SELECT COUNT(*) FROM replay_pool)   AS replay_rows;

-- C) Survey: convert text to numbers
INSERT INTO fact_survey
SELECT CAST(person_id AS UNSIGNED),
  ROUND(CAST(Diabetes_binary AS DECIMAL(5,1))), ROUND(CAST(HighBP AS DECIMAL(5,1))),
  ROUND(CAST(HighChol AS DECIMAL(5,1))), CAST(BMI AS DECIMAL(5,1)),
  ROUND(CAST(Smoker AS DECIMAL(5,1))), ROUND(CAST(PhysActivity AS DECIMAL(5,1))),
  ROUND(CAST(Veggies AS DECIMAL(5,1))), ROUND(CAST(Sex AS DECIMAL(5,1))),
  ROUND(CAST(Age AS DECIMAL(5,1))),
  ROUND(CAST(HeartDiseaseorAttack AS DECIMAL(5,1)))
FROM stg_survey;
SELECT COUNT(*) AS survey_rows, SUM(diabetes) AS diabetic, SUM(heart_disease) AS heart_cases FROM fact_survey;