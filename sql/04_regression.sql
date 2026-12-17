CREATE TEMP TABLE fixture_check (ok integer NOT NULL CHECK(ok=1));
INSERT INTO fixture_check
SELECT CASE WHEN COUNT(*)=2920 AND SUM(gross)=2916562 AND SUM(good)=2795223
 AND SUM(sold)=2586090 AND SUM(revenue_p)=952323822
 AND SUM(profit_p)=175022732 AND SUM(quality_p)=9525066
 AND SUM(repair_p)=713499 THEN 1 ELSE 0 END
FROM runs JOIN calendar USING(day_id) WHERE yr=2025;

-- Every year must exhibit seasonal mix, even after variation in orders.
INSERT INTO fixture_check
SELECT CASE WHEN COUNT(*)=5 THEN 1 ELSE 0 END FROM (
 SELECT yr FROM runs JOIN calendar USING(day_id) GROUP BY yr
 HAVING AVG(CASE WHEN sku='C' AND mo BETWEEN 6 AND 8 THEN demand END)
      > AVG(CASE WHEN sku='C' AND mo IN (1,2,12) THEN demand END)
 AND AVG(CASE WHEN sku='D' AND mo BETWEEN 6 AND 8 THEN demand END)
      < AVG(CASE WHEN sku='D' AND mo IN (1,2,12) THEN demand END)
 AND AVG(CASE WHEN sku='B' AND mo=12 AND dom BETWEEN 10 AND 23 THEN demand END)
      > AVG(CASE WHEN sku='B' AND mo=11 THEN demand END)
) AS seasonal;
INSERT INTO fixture_check SELECT CASE WHEN COUNT(*)=8 THEN 1 ELSE 0 END
FROM runs JOIN calendar USING(day_id) WHERE work_date='2024-02-29';
DROP TABLE fixture_check;

SELECT yr,SUM(revenue_p) AS revenue_p,SUM(profit_p) AS profit_p,
 SUM(sold) AS sold,SUM(demand) AS demand FROM runs JOIN calendar USING(day_id)
 GROUP BY yr ORDER BY yr;
