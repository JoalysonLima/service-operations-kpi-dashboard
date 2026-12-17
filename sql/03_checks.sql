-- Fail on a broken reconciliation, including missing runs.
CREATE TEMP TABLE assertions (ok integer NOT NULL CHECK(ok=1));
INSERT INTO assertions SELECT CASE WHEN COUNT(*)=14608 AND COUNT(DISTINCT day_id)=1826
 AND SUM(CASE WHEN gross<>good+rejects OR sold+shortage<>demand
 OR sold+surplus<>good OR surplus*shortage<>0 OR sold<0
 OR profit_p<>revenue_p-variable_p-fixed_p
 OR (shortage=0 AND (quality_p<>0 OR repair_p<>0))
 THEN 1 ELSE 0 END)=0 THEN 1 ELSE 0 END FROM runs;
DROP TABLE assertions;

SELECT COUNT(*) AS runs,SUM(gross) AS gross,SUM(good) AS good,SUM(sold) AS sold,
 SUM(revenue_p) AS revenue_p,SUM(profit_p) AS profit_p,
 SUM(repair_p)-900000 AS repair_net_p,SUM(quality_p)-2500000 AS quality_net_p
FROM runs JOIN calendar USING(day_id) WHERE yr=2025;

WITH monthly AS (
 SELECT substr(CAST(work_date AS text),1,7) AS period,line_id,
 SUM(profit_p) AS profit_p,SUM(shortage) AS shortage,SUM(surplus) AS surplus,
 SUM(repair_p) AS repair_p,SUM(quality_p) AS quality_p
 FROM runs JOIN calendar USING(day_id) GROUP BY 1,2
)
SELECT *,profit_p-LAG(profit_p) OVER(PARTITION BY line_id ORDER BY period) AS change_p
FROM monthly ORDER BY period,line_id;
