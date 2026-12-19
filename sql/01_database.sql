-- ============================================================
-- Project: Northbridge Foods | Manufacturing Analytics
-- File: 01_database.sql
-- Description: Create the PostgreSQL database
-- Database: PostgreSQL
-- ============================================================

CREATE DATABASE northbridge_foods
    WITH 
    OWNER = postgres
    ENCODING = 'UTF8'
    TEMPLATE = template0;