CREATE VIEW runs AS
WITH volume AS (
 SELECT p.*,speed,price_p*price_idx/100-discount_p AS price_p,
 cost_p*cost_idx/100 AS cost_p,(240-downtime)*speed AS gross
 FROM production p JOIN product USING(sku) JOIN line USING(line_id)
 JOIN channel USING(channel_id) JOIN calendar USING(day_id) JOIN trading_year USING(yr)
), output_qty AS (
 SELECT *,gross*reject_pct/100 AS rejects FROM volume
), dispatch AS (
 SELECT *,gross-rejects AS good,
 CASE WHEN gross-rejects<demand THEN gross-rejects ELSE demand END AS sold
 FROM output_qty
), capacity AS (
 SELECT *,demand-sold AS shortage,good-sold AS surplus,
 (fault_minutes/2)*speed*(100-reject_pct)/100 AS repair_cap,
 rejects-gross*(CASE WHEN reject_pct>=2 THEN reject_pct-2 ELSE 0 END)/100 AS quality_cap
 FROM dispatch
), scenario AS (
 SELECT *,CASE WHEN shortage<repair_cap THEN shortage ELSE repair_cap END AS extra,
 CASE WHEN shortage<quality_cap THEN shortage ELSE quality_cap END AS saved,
 sold*price_p AS revenue_p,gross*cost_p AS variable_p
 FROM capacity
)
SELECT day_id,line_id,channel_id,sku,plan,demand,downtime,gross,rejects,good,sold,shortage,surplus,
 revenue_p,variable_p,fixed_p,revenue_p-variable_p-fixed_p AS profit_p,
 extra*price_p-((extra*100+99-reject_pct)/(100-reject_pct))*cost_p AS repair_p,
 saved*price_p AS quality_p
FROM scenario;
