-- ============================================================
-- Project: Northbridge Foods | Manufacturing Analytics
-- File: 03_seed_data.sql
-- Description: Populate database tables with synthetic data
-- Database: PostgreSQL
-- ============================================================

-- ============================================================
-- Insert product master data
-- ============================================================

INSERT INTO product (
    sku,
    product_name,
    base_price,
    base_cost
)
VALUES
    ('SKU001', 'Classic Meals', 2.85, 1.88),
    ('SKU002', 'Premium Roasts', 3.65, 2.31),
    ('SKU003', 'Salad Bowls', 2.60, 1.66),
    ('SKU004', 'Family Pies', 3.45, 2.25);
-- ============================================================
-- Insert production line master data
-- ============================================================

INSERT INTO production_line (
    line_code,
    line_name,
    units_per_minute
)
VALUES 
    ('L1', 'Production Line 1', 4),
    ('L2', 'Production Line 2', 5),
    ('L3', 'Production Line 3', 5),
    ('L4', 'Production Line 4', 4);
-- ============================================================
-- Insert sales channel master data
-- ============================================================

INSERT INTO sales_channel (
    channel_name,
    unit_discount
)
VALUES 
    ('Retail', 0.00),
    ('Wholesale', 0.18);
-- ============================================================
-- Insert annual economic parameters
-- ============================================================

INSERT INTO trading_year (
    trading_year,
    price_index,
    cost_index,
    demand_index,
    fixed_cost_per_batch
)
VALUES 
    (2021, 100.00, 100.00, 94.00, 175.00),
    (2022, 104.00, 112.00, 96.00, 183.00),
    (2023, 112.00, 118.00, 98.00, 190.00),
    (2024, 117.00, 120.00, 100.00, 195.00),
    (2025, 120.00, 122.00, 103.00, 200.00);
-- ============================================================
-- Generate calendar data from 2021 to 2025
-- ============================================================

INSERT INTO calendar (
    calendar_date,
    trading_year,
    quarter_number,
    month_number,
    month_name,
    week_number,
    day_of_month,
    day_of_week,
    day_name,
    is_weekend,
    season
)
SELECT
    calendar_date::DATE AS calendar_date,
    EXTRACT(YEAR FROM calendar_date) AS trading_year,
    EXTRACT(QUARTER FROM calendar_date) AS quarter_number,
    EXTRACT(MONTH FROM calendar_date) AS month_number,
    TO_CHAR(calendar_date, 'FMMonth') AS month_name,
    EXTRACT(WEEK FROM calendar_date) AS week_number,
    EXTRACT(DAY FROM calendar_date) AS day_of_month,
    EXTRACT(ISODOW FROM calendar_date) AS day_of_week,
    TO_CHAR(calendar_date, 'FMDay') AS day_name,

    EXTRACT(ISODOW FROM calendar_date) IN (6, 7)
        AS is_weekend,

    CASE
        WHEN EXTRACT(MONTH FROM calendar_date) IN (12, 1, 2)
            THEN 'Winter'
        WHEN EXTRACT(MONTH FROM calendar_date) IN (3, 4, 5)
            THEN 'Spring'
        WHEN EXTRACT(MONTH FROM calendar_date) IN (6, 7, 8)
            THEN 'Summer'
        ELSE 'Autumn'
    END AS season

FROM generate_series(
    TIMESTAMP '2021-01-01',
    TIMESTAMP '2025-12-31',
    INTERVAL '1 day'
) AS dates(calendar_date);