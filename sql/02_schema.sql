-- ============================================================
-- Project: Northbridge Foods | Manufacturing Analytics
-- File: 02_schema.sql
-- Description: Create database tables and integrity constraints
-- Database: PostgreSQL
-- ============================================================

-- ============================================================
-- Table: product
-- Description: Store product master data and base unit prices
-- ============================================================

CREATE TABLE product (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku VARCHAR(20) NOT NULL UNIQUE,
    product_name VARCHAR(100) NOT NULL,
    base_price NUMERIC(10, 2) NOT NULL CHECK (base_price > 0),
    base_cost NUMERIC(10, 2) NOT NULL CHECK (base_cost >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================================
-- Table: production_line
-- Description: Store production lines and processing capacity
-- ============================================================

CREATE TABLE production_line (
    line_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    line_code VARCHAR(10) NOT NULL UNIQUE,
    line_name VARCHAR(100) NOT NULL,
    units_per_minute INTEGER NOT NULL CHECK (units_per_minute > 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================================
-- Table: sales_channel
-- Description: Store sales channels and commercial discounts
-- ============================================================

CREATE TABLE sales_channel (
    channel_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    channel_name VARCHAR(50) NOT NULL UNIQUE,
    unit_discount NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (unit_discount >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================================
-- Table: trading_year
-- Description: Store annual economic and demand parameters
-- ============================================================

CREATE TABLE trading_year (
    trading_year SMALLINT PRIMARY KEY,
    price_index NUMERIC(6, 2) NOT NULL CHECK (price_index > 0),
    cost_index NUMERIC(6, 2) NOT NULL CHECK (cost_index > 0 ),
    demand_index NUMERIC(6, 2) NOT NULL CHECK (demand_index > 0),
    fixed_cost_per_batch NUMERIC(10, 2) NOT NULL CHECK (fixed_cost_per_batch >= 0)
);

-- ============================================================
-- Table: calendar
-- Description: Store calendar attributes for time-based analysis
-- ============================================================

CREATE TABLE calendar (
    calendar_date DATE PRIMARY KEY,
    trading_year SMALLINT NOT NULL 
        REFERENCES trading_year(trading_year)
        CHECK (trading_year = EXTRACT(YEAR FROM calendar_date)),
    quarter_number SMALLINT NOT NULL CHECK (quarter_number BETWEEN 1 AND 4),
    month_number SMALLINT NOT NULL CHECK (month_number BETWEEN 1 AND 12),
    month_name VARCHAR(10) NOT NULL,
    week_number SMALLINT NOT NULL CHECK (week_number BETWEEN 1 AND 53),
    day_of_month SMALLINT NOT NULL CHECK (day_of_month BETWEEN 1 AND 31),
    day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
    day_name VARCHAR(10) NOT NULL,
    is_weekend BOOLEAN NOT NULL,
    season VARCHAR(10) NOT NULL CHECK (season IN ('Spring', 'Summer', 'Autumn', 'Winter'))
);

-- ============================================================
-- Table: production
-- Description: Store daily production batches, demand,
-- operational downtime and quality losses
-- ============================================================

CREATE TABLE production (
    production_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    production_date DATE NOT NULL 
        REFERENCES calendar(calendar_date),
    product_id INTEGER NOT NULL 
        REFERENCES product(product_id),
    line_id INTEGER NOT NULL 
        REFERENCES production_line(line_id),
    channel_id INTEGER NOT NULL
        REFERENCES sales_channel(channel_id),
    planned_quantity INTEGER NOT NULL CHECK (planned_quantity > 0),
    demand_quantity INTEGER NOT NULL CHECK (demand_quantity >= 0),
    scheduled_minutes SMALLINT NOT NULL DEFAULT 240 CHECK (scheduled_minutes = 240),
    downtime_minutes SMALLINT NOT NULL DEFAULT 0 CHECK (downtime_minutes >= 0),
    fault_minutes SMALLINT NOT NULL DEFAULT 0 CHECK (fault_minutes >= 0),
    produced_quantity INTEGER NOT NULL CHECK (produced_quantity >= 0),
    rejected_quantity INTEGER NOT NULL CHECK (rejected_quantity >= 0),

    -- Business rules and integrity constraints
    CONSTRAINT chk_downtime
        CHECK (downtime_minutes <= scheduled_minutes),

    CONSTRAINT chk_fault_minutes
        CHECK (fault_minutes <= downtime_minutes),

    CONSTRAINT chk_rejected_quantity
        CHECK (rejected_quantity <= produced_quantity),

    CONSTRAINT uq_production_batch
        UNIQUE (production_date, line_id, channel_id)
);