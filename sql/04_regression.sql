-- Frozen fixture totals. Change only when business assumptions change.
CREATE TEMP TABLE fixture_check (ok integer NOT NULL CHECK(ok=1));
INSERT INTO fixture_check
SELECT CASE WHEN SUM(gross)=1442537 AND SUM(good)=1378105
 AND SUM(sold)=1360381 AND SUM(revenue_p)=424118905
 AND SUM(profit_p)=102952820 AND SUM(quality_p)=6065990
 AND SUM(repair_p)=1142244
 AND SUM(CASE WHEN line_id='L1' THEN repair_p ELSE 0 END)=0
 AND SUM(CASE WHEN day_id BETWEEN 91 AND 181 THEN shortage ELSE 0 END)=40340
 THEN 1 ELSE 0 END FROM runs;
DROP TABLE fixture_check;
