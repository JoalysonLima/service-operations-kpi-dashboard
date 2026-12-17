-- Run in a new, dedicated database. One transaction, no destructive reset.
BEGIN;
CREATE TABLE product (
 sku text PRIMARY KEY, label text NOT NULL,
 price_p integer NOT NULL CHECK(price_p > 0),
 cost_p integer NOT NULL CHECK(cost_p > 0)
);
INSERT INTO product VALUES
 ('A','Classic meals',285,188),('B','Premium roasts',365,231),
 ('C','Salad bowls',260,166),('D','Family pies',345,225);
CREATE TABLE line (line_id text PRIMARY KEY, speed integer NOT NULL CHECK(speed>0));
INSERT INTO line VALUES ('L1',4),('L2',5),('L3',5),('L4',4);
CREATE TABLE channel (
 channel_id integer PRIMARY KEY, channel_name text UNIQUE NOT NULL,
 discount_p integer NOT NULL CHECK(discount_p>=0)
);
INSERT INTO channel VALUES (1,'Retail',0),(2,'Wholesale',18);

-- Fictional index relative to 2021. Input pressure precedes repricing.
CREATE TABLE trading_year (
 yr integer PRIMARY KEY, price_idx integer NOT NULL, cost_idx integer NOT NULL,
 demand_idx integer NOT NULL, allocation_p integer NOT NULL
);
INSERT INTO trading_year VALUES
 (2021,100,100,94,17500),(2022,104,112,96,18300),(2023,112,118,98,19000),
 (2024,117,120,100,19500),(2025,120,122,103,20000);

CREATE TABLE calendar (day_id integer PRIMARY KEY, work_date date NOT NULL UNIQUE,
 yr integer NOT NULL REFERENCES trading_year, mo integer NOT NULL, dom integer NOT NULL, dow integer NOT NULL);
WITH RECURSIVE days(n) AS (
 SELECT 1 UNION ALL SELECT n+1 FROM days WHERE n<1826
), dates AS (SELECT n, DATE '2021-01-01' + (n-1) AS dt FROM days)
INSERT INTO calendar SELECT n,dt,EXTRACT(YEAR FROM dt),EXTRACT(MONTH FROM dt),
 EXTRACT(DAY FROM dt),EXTRACT(DOW FROM dt) FROM dates;

CREATE TABLE production (
 day_id integer REFERENCES calendar, line_id text REFERENCES line,
 channel_id integer REFERENCES channel, sku text NOT NULL REFERENCES product,
 plan integer NOT NULL CHECK(plan>0), demand integer NOT NULL CHECK(demand>=0),
 downtime integer NOT NULL CHECK(downtime BETWEEN 0 AND 240),
 fault_minutes integer NOT NULL CHECK(fault_minutes BETWEEN 0 AND downtime),
 reject_pct integer NOT NULL CHECK(reject_pct BETWEEN 0 AND 99),
 fixed_p integer NOT NULL CHECK(fixed_p>=0),
 PRIMARY KEY(day_id,line_id,channel_id), UNIQUE(day_id,sku,channel_id)
);
-- Each SKU rotates weekly. One dedicated packing slot per contract.
WITH schedule AS (
 SELECT day_id AS d,line_id,channel_id,yr,mo,dom,dow,demand_idx,allocation_p,
 substr('ABCD',1+(((day_id-1)/7+CAST(substr(line_id,2,1) AS integer)-1)%4),1) AS sku,
 CASE WHEN line_id='L2' AND yr=2025 AND mo BETWEEN 4 AND 6 THEN 30 ELSE 0 END AS fault
 FROM calendar JOIN trading_year USING(yr) CROSS JOIN line CROSS JOIN channel
), forecast AS (
 SELECT *,
 CASE WHEN channel_id=1 THEN 970 ELSE 876 END *
 demand_idx * (100 +
 CASE WHEN mo=12 AND dom BETWEEN 10 AND 23 AND sku='B' THEN 38
      WHEN mo BETWEEN 6 AND 8 AND sku='C' THEN 24
      WHEN mo BETWEEN 6 AND 8 AND sku='D' THEN -13
      WHEN mo IN (11,12,1,2) AND sku='D' THEN 17
      WHEN mo IN (11,12,1,2) AND sku='C' THEN -15 ELSE 0 END +
 CASE WHEN mo=12 AND dom>=24 THEN -32 WHEN mo=1 AND dom<=10 THEN -12
      WHEN dow IN (4,5) AND channel_id=1 THEN 8 WHEN dow=0 THEN -7 ELSE 0 END
 )/10000 AS expected
 FROM schedule
), samples AS (
 SELECT *, (d*7919+d*d*13+channel_id*331+CAST(substr(line_id,2,1) AS integer)*113)%10007 AS noise
 FROM forecast
)
INSERT INTO production
SELECT d,line_id,channel_id,sku,expected,expected*(92+noise%17)/100,
 7+(noise/17)%19+fault,fault,
 2+(noise/323)%5+CASE WHEN fault>0 THEN 4 ELSE 0 END,allocation_p
FROM samples;
COMMIT;
