-- 05_content.sql
USE diabetes_dw;
SET SQL_SAFE_UPDATES = 0;

UPDATE dim_organ SET organ_name = 'Blood circulation' WHERE organ_id = 1;

DELETE FROM dim_reason;
DELETE FROM dim_factor_tip;
DELETE FROM dim_organ_tip;

INSERT INTO dim_reason VALUES
(1,'Excess body fat, especially around the waist, makes the body less responsive to insulin.','CDC'),
(2,'Low physical activity reduces how well muscles use blood sugar, raising type 2 risk.','CDC'),
(3,'High blood pressure often occurs with insulin resistance and adds to blood-vessel damage.','ADA'),
(4,'High cholesterol and diabetes often occur together, and both raise heart risk.','ADA'),
(5,'Smoking raises the risk of developing type 2 diabetes and of complications.','CDC'),
(6,'Diets low in vegetables and high in sugary or refined foods are linked with higher risk.','CDC');

INSERT INTO dim_factor_tip VALUES
(1,'Even modest weight loss can lower the risk of developing type 2 diabetes.','CDC'),
(2,'Aim for regular physical activity, commonly about 150 minutes a week.','CDC'),
(3,'Check blood pressure regularly and follow your doctor''s advice.','ADA'),
(4,'Get cholesterol checked and manage it with diet, activity and prescribed medicines.','ADA'),
(5,'Quitting smoking lowers risk; ask your doctor about support to quit.','CDC'),
(6,'Eat more vegetables and whole grains, and cut back on sugary drinks.','CDC');

-- condition 1 = prevention tips, condition 2 = managing a complication
INSERT INTO dim_organ_tip VALUES
(1,1,'Check your feet every day for cuts, sores or colour changes.','CDC'),
(1,1,'Do not smoke: smoking narrows blood vessels and slows healing.','CDC'),
(1,2,'See a doctor promptly for a foot sore that does not heal, or cold, painful or discoloured legs.','ADA'),
(2,1,'Get kidney tests (urine albumin and eGFR) every year.','NIDDK'),
(2,1,'Keep blood pressure controlled, since high pressure speeds kidney damage.','NIDDK'),
(2,2,'Follow your care team''s plan for blood pressure and kidney-protecting medicines.','NIDDK'),
(3,1,'Check your feet daily for cuts, blisters or numbness.','CDC'),
(3,1,'Wear well-fitting shoes and avoid walking barefoot.','CDC'),
(3,2,'Report numbness, tingling or foot sores to a doctor early.','ADA'),
(4,1,'Keep blood pressure and cholesterol in range, stay active, and do not smoke.','CDC'),
(4,2,'Take prescribed heart medicines and keep regular follow-up visits.','ADA');

-- Check: should return 6, 6, 11
SELECT (SELECT COUNT(*) FROM dim_reason) AS reasons,
       (SELECT COUNT(*) FROM dim_factor_tip) AS factor_tips,
       (SELECT COUNT(*) FROM dim_organ_tip) AS organ_tips;