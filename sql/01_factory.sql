-- Run in a new, dedicated database. One transaction, no destructive reset.
BEGIN;
CREATE TABLE product (
 sku text PRIMARY KEY, label text NOT NULL,
 price_p integer NOT NULL CHECK(price_p > 0),
 cost_p integer NOT NULL CHECK(cost_p > 0)
);
INSERT INTO product VALUES ('A','Classic 250g',285,188),('B','Premium 300g',365,231);
CREATE TABLE line (line_id text PRIMARY KEY, speed integer NOT NULL CHECK(speed>0));
INSERT INTO line VALUES ('L1',4),('L2',5);
CREATE TABLE calendar (day_id integer PRIMARY KEY, work_date date NOT NULL UNIQUE);
WITH RECURSIVE days(n) AS (
 SELECT 1 UNION ALL SELECT n+1 FROM days WHERE n<365
)
INSERT INTO calendar SELECT n, DATE '2025-01-01' + (n-1) FROM days;

CREATE TABLE production (
 day_id integer REFERENCES calendar, line_id text REFERENCES line,
 sku text NOT NULL REFERENCES product, plan integer NOT NULL CHECK(plan>0),
 demand integer NOT NULL CHECK(demand>=0),
 downtime integer NOT NULL CHECK(downtime BETWEEN 0 AND 480),
 fault_minutes integer NOT NULL CHECK(fault_minutes BETWEEN 0 AND downtime),
 reject_pct integer NOT NULL CHECK(reject_pct BETWEEN 0 AND 99),
 fixed_p integer NOT NULL CHECK(fixed_p>=0),
 PRIMARY KEY(day_id,line_id)
);
WITH schedule AS (
 SELECT day_id AS d,line_id,speed,
 CASE WHEN line_id='L2' AND day_id BETWEEN 91 AND 181 THEN 60 ELSE 0 END AS fault
 FROM calendar CROSS JOIN line
)
INSERT INTO production
SELECT d,line_id,CASE WHEN (d+speed)%3=0 THEN 'B' ELSE 'A' END,
 430*speed, (395+(17*d+speed*11)%80+
 CASE WHEN d BETWEEN 244 AND 334 THEN 40 ELSE 0 END)*speed,
 15+(d*13+speed)%36+fault, fault,
 2+(d*7+speed)%5+CASE WHEN fault>0 THEN 4 ELSE 0 END,40000
FROM schedule;
COMMIT;
