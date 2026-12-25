
CREATE DATABASE IF NOT EXISTS diabetes_dw;
USE diabetes_dw;

CREATE TABLE stg_encounter (
  encounter_id VARCHAR(20), patient_nbr VARCHAR(20), race VARCHAR(30),
  gender VARCHAR(20), age VARCHAR(10), discharge_disposition_id VARCHAR(5),
  time_in_hospital VARCHAR(5), num_medications VARCHAR(5), number_diagnoses VARCHAR(5),
  diag_1 VARCHAR(10), diag_2 VARCHAR(10), diag_3 VARCHAR(10),
  A1Cresult VARCHAR(15), readmitted VARCHAR(5));

CREATE TABLE stg_survey (
  person_id VARCHAR(12), Diabetes_binary VARCHAR(8), HighBP VARCHAR(8), HighChol VARCHAR(8),
  BMI VARCHAR(10), Smoker VARCHAR(8), PhysActivity VARCHAR(8), Veggies VARCHAR(8),
  Sex VARCHAR(8), Age VARCHAR(8), HeartDiseaseorAttack VARCHAR(8));

-- Organ dimensions
CREATE TABLE dim_organ (organ_id INT PRIMARY KEY, organ_name VARCHAR(20));
INSERT INTO dim_organ VALUES (1,'Eyes'),(2,'Kidney'),(3,'Nerves'),(4,'Heart');
CREATE TABLE dim_condition (condition_id INT PRIMARY KEY, condition_name VARCHAR(25));
INSERT INTO dim_condition VALUES (1,'No complication coded'),(2,'Complication');
CREATE TABLE dim_image (organ_id INT, condition_id INT, image_url TEXT,
  PRIMARY KEY (organ_id, condition_id));

-- Hospital fact table and the pool used by the live feed
CREATE TABLE fact_encounter (
  encounter_id BIGINT PRIMARY KEY, patient_nbr BIGINT, race VARCHAR(30), gender VARCHAR(10),
  age_bracket VARCHAR(10), age_mid INT, time_in_hospital INT, num_medications INT,
  number_diagnoses INT, a1c_result VARCHAR(15),
  diag_1 VARCHAR(10), diag_2 VARCHAR(10), diag_3 VARCHAR(10), readmitted VARCHAR(5),
  loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE replay_pool LIKE fact_encounter;

-- Survey fact table and reason dimensions
CREATE TABLE fact_survey (
  person_id INT PRIMARY KEY, diabetes TINYINT, high_bp TINYINT, high_chol TINYINT,
  bmi DECIMAL(5,1), smoker TINYINT, phys_activity TINYINT, veggies TINYINT,
  sex TINYINT, age_code INT, heart_disease TINYINT);
CREATE TABLE dim_factor (factor_id INT PRIMARY KEY, factor_name VARCHAR(30));
INSERT INTO dim_factor VALUES (1,'Obesity (BMI 30+)'),(2,'Physical inactivity'),
 (3,'High blood pressure'),(4,'High cholesterol'),(5,'Smoking'),(6,'Low vegetable intake');
CREATE TABLE dim_state (state_id INT PRIMARY KEY, state_name VARCHAR(25));
INSERT INTO dim_state VALUES (1,'Factor absent'),(2,'Factor present');


CREATE TABLE dim_group (diabetes TINYINT PRIMARY KEY, group_label VARCHAR(30));
INSERT INTO dim_group VALUES (0,'Non-diabetic'),(1,'Diabetes or prediabetes');
CREATE TABLE dim_heart_status (heart_disease TINYINT PRIMARY KEY, status_label VARCHAR(30));
INSERT INTO dim_heart_status VALUES (0,'No heart disease or attack'),(1,'Heart disease or attack');


CREATE TABLE dim_reason (factor_id INT, reason_text VARCHAR(300), source_name VARCHAR(30));
CREATE TABLE dim_factor_tip (factor_id INT, tip_text VARCHAR(255), source_name VARCHAR(30));
CREATE TABLE dim_organ_tip (organ_id INT, condition_id INT, tip_text VARCHAR(255), source_name VARCHAR(30));