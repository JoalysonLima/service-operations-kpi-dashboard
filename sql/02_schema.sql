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