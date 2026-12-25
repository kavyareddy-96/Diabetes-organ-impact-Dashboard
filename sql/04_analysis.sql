-- 4_analysis.sql
USE diabetes_dw;

-- 1) CTE: complication rate by A1C result
WITH by_a1c AS (
  SELECT a1c_result, COUNT(*) n, SUM(complication_count>0) c
  FROM vw_patient_risk GROUP BY a1c_result)
SELECT a1c_result, n, ROUND(100*c/n,1) AS rate_pct FROM by_a1c ORDER BY rate_pct DESC;

-- 2) Window function: rank age groups by complication rate
SELECT age_group, ROUND(100*AVG(complication_count>0),1) AS rate_pct,
       RANK() OVER (ORDER BY AVG(complication_count>0) DESC) AS rnk
FROM vw_patient_risk GROUP BY age_group;

-- 3) CTE on the survey: diabetes rate by number of risk factors
WITH f AS (
  SELECT person_id, diabetes AS d,
         (bmi>=30)+(phys_activity=0)+(high_bp=1)+(high_chol=1)+(smoker=1)+(veggies=0) AS n_factors
  FROM fact_survey)
SELECT n_factors, COUNT(*) people, ROUND(100*AVG(d),1) AS diabetes_rate_pct
FROM f GROUP BY n_factors ORDER BY n_factors;

-- 4) Stored procedure: organ summary by age group
DROP PROCEDURE IF EXISTS sp_organ_summary;
DELIMITER $$
CREATE PROCEDURE sp_organ_summary(IN p_organ INT)
BEGIN
  SELECT p.age_group, COUNT(*) AS n, SUM(s.condition_id=2) AS complications,
         ROUND(100*AVG(s.condition_id=2),1) AS rate_pct
  FROM vw_organ_status s JOIN vw_patient_risk p ON p.encounter_id=s.encounter_id
  WHERE s.organ_id=p_organ GROUP BY p.age_group;
END$$
DELIMITER ;
CALL sp_organ_summary(2);

-- 5) Heart disease rate: non-diabetic vs diabetic (survey)
SELECT g.group_label, COUNT(*) AS people, ROUND(100*AVG(s.heart_disease),1) AS heart_rate_pct
FROM fact_survey s JOIN dim_group g ON g.diabetes = s.diabetes GROUP BY g.group_label;

-- 6) Index with EXPLAIN before and after
EXPLAIN SELECT COUNT(*) FROM fact_encounter WHERE age_mid BETWEEN 60 AND 79;
CREATE INDEX idx_age_mid ON fact_encounter(age_mid);
EXPLAIN SELECT COUNT(*) FROM fact_encounter WHERE age_mid BETWEEN 60 AND 79;