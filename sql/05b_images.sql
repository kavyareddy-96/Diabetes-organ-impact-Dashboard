-- 5b_images.sql
USE diabetes_dw;
SET SQL_SAFE_UPDATES = 0;

-- Organ images (condition 1 = normal, 2 = complication)
DELETE FROM dim_image;
INSERT INTO dim_image VALUES
(1,1,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/circulation_normal.PNG'),
(1,2,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/circulation_complication.PNG'),
(2,1,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/kidney_normal.PNG'),
(2,2,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/kidney_complication.PNG'),
(3,1,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/nerves_normal.PNG'),
(3,2,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/nerves_complication.PNG'),
(4,1,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/heart_normal.PNG'),
(4,2,'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Organs/heart_complication.PNG');

-- Slicer icons: one per organ, plus one for "All" (kept in a small table)
ALTER TABLE dim_organ ADD COLUMN icon_url VARCHAR(300);
UPDATE dim_organ SET icon_url =
  CASE organ_id
    WHEN 1 THEN 'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Icons/icon_Circulation.PNG'
    WHEN 2 THEN 'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Icons/icon_kidney.PNG'
    WHEN 3 THEN 'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Icons/icon_nerves.PNG'
    WHEN 4 THEN 'https://raw.githubusercontent.com/kavyareddy-96/Diabetes-organ-impact-Dashboard/main/assets/Icons/icon_heart.PNG'
  END;

-- Checks
SELECT COUNT(*) AS image_rows FROM dim_image;
SELECT organ_id, organ_name, icon_url FROM dim_organ;