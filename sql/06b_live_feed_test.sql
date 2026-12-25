USE diabetes_dw;
CALL release_batch(50);
SELECT (SELECT COUNT(*) FROM fact_encounter) AS fact_rows,
       (SELECT COUNT(*) FROM replay_pool)    AS pool_rows;
       
CALL reset_live_feed();
SELECT (SELECT COUNT(*) FROM fact_encounter) AS fact_rows,
       (SELECT COUNT(*) FROM replay_pool)    AS pool_rows;