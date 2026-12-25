-- ============================================================
-- FIFA WORLD CUP 2026 PLAYER PERFORMANCE ANALYTICS
-- Phase 5 — SQL Project
-- File: 01_database_setup.sql
-- Purpose: Database Creation & Setup
-- Author: FIFA Analytics Project
-- ============================================================

-- ============================================================
-- STEP 1: CREATE DATABASE
-- ============================================================

-- Drop the database if it already exists (use with caution in production)
DROP DATABASE IF EXISTS fifa_world_cup_2026;

-- Create the database with UTF-8 encoding
CREATE DATABASE fifa_world_cup_2026
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Use the newly created database
USE fifa_world_cup_2026;

-- ============================================================
-- CONFIRMATION
-- ============================================================
SELECT 'DATABASE fifa_world_cup_2026 CREATED SUCCESSFULLY' AS status;
