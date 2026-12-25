-- 06_live_feed.sql : simulated live feed for the diabetes dashboard
-- Prerequisite (run once, while replay_pool is still full):
--   CREATE TABLE replay_pool_backup AS SELECT * FROM replay_pool;
USE diabetes_dw;

DROP PROCEDURE IF EXISTS release_batch;
DROP PROCEDURE IF EXISTS reset_live_feed;
DROP EVENT IF EXISTS ev_live_feed;

DELIMITER $$

-- Moves the next n rows from the pool into the fact table and stamps loaded_at
CREATE PROCEDURE release_batch(IN n INT)
BEGIN
  DROP TEMPORARY TABLE IF EXISTS tmp_ids;
  CREATE TEMPORARY TABLE tmp_ids AS
    SELECT encounter_id FROM replay_pool ORDER BY encounter_id LIMIT n;

  START TRANSACTION;
  INSERT INTO fact_encounter
    SELECT * FROM replay_pool
    WHERE encounter_id IN (SELECT encounter_id FROM tmp_ids);
  UPDATE fact_encounter SET loaded_at = NOW()
    WHERE encounter_id IN (SELECT encounter_id FROM tmp_ids);
  DELETE FROM replay_pool
    WHERE encounter_id IN (SELECT encounter_id FROM tmp_ids);
  COMMIT;

  DROP TEMPORARY TABLE tmp_ids;
END$$

-- Puts everything back to the starting state so the demo can be repeated
CREATE PROCEDURE reset_live_feed()
BEGIN
  DELETE FROM fact_encounter
   WHERE encounter_id IN (SELECT encounter_id FROM replay_pool_backup);
  TRUNCATE TABLE replay_pool;
  INSERT INTO replay_pool SELECT * FROM replay_pool_backup;
END$$

-- Every 1 minute release 50 rows. Starts DISABLED; enable only for the demo:
--   ALTER EVENT ev_live_feed ENABLE;   /   ALTER EVENT ev_live_feed DISABLE;
CREATE EVENT ev_live_feed
ON SCHEDULE EVERY 1 MINUTE
DISABLE
DO CALL release_batch(50)$$

DELIMITER ;