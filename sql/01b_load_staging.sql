-- 1b_load_staging.sql

USE diabetes_dw;
SET GLOBAL local_infile = 1;

-- Hospital file
TRUNCATE TABLE stg_encounter;
LOAD DATA LOCAL INFILE 'C:/Users/ADMIN/Documents/diabetes-dashboard/data/hospital_trimmed.csv'
INTO TABLE stg_encounter
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(encounter_id, patient_nbr, race, gender, age, discharge_disposition_id, time_in_hospital,
 num_medications, diag_1, diag_2, diag_3, number_diagnoses, A1Cresult, readmitted);

-- Survey file
TRUNCATE TABLE stg_survey;
LOAD DATA LOCAL INFILE 'C:/Users/ADMIN/Documents/diabetes-dashboard/data/survey_trimmed.csv'
INTO TABLE stg_survey
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(Diabetes_binary, HighBP, HighChol, BMI, Smoker, HeartDiseaseorAttack,
 PhysActivity, Veggies, Sex, Age, person_id);