-- =========================================================
-- End-to-End Project: dbt x Snowflake
-- Step 01 - Environment setup
-- Creates the pipeline role, compute, cost guardrail,
-- database, and medallion schemas.
-- Run once, as ACCOUNTADMIN.
-- =========================================================
USE ROLE ACCOUNTADMIN;

-- ---------------------------------------------------------
-- 1. Security: dedicated role for the pipeline
--    (dbt and ingestion never run as ACCOUNTADMIN)
-- ---------------------------------------------------------
CREATE ROLE IF NOT EXISTS DE_ROLE;
GRANT ROLE DE_ROLE TO ROLE SYSADMIN;   -- keeps the role hierarchy clean
SET my_user = CURRENT_USER();
GRANT ROLE DE_ROLE TO USER IDENTIFIER($my_user);

-- ---------------------------------------------------------
-- 2. Compute: XS warehouse that suspends after 60 seconds idle
-- ---------------------------------------------------------
CREATE WAREHOUSE IF NOT EXISTS NAMASTE_WH
  WAREHOUSE_SIZE      = 'XSMALL'
  AUTO_SUSPEND        = 60
  AUTO_RESUME         = TRUE
  INITIALLY_SUSPENDED = TRUE;

-- ---------------------------------------------------------
-- 3. Cost control: monthly budget of 10 credits
--    Notify at 80%, suspend the warehouse at 100%
-- ---------------------------------------------------------
CREATE OR REPLACE RESOURCE MONITOR NAMASTE_RM
  WITH CREDIT_QUOTA    = 10
       FREQUENCY       = MONTHLY
       START_TIMESTAMP = IMMEDIATELY
  TRIGGERS ON 80  PERCENT DO NOTIFY
           ON 100 PERCENT DO SUSPEND;

ALTER WAREHOUSE NAMASTE_WH SET RESOURCE_MONITOR = NAMASTE_RM;

-- ---------------------------------------------------------
-- 4. Least-privilege grants for the pipeline role
-- ---------------------------------------------------------
GRANT USAGE, OPERATE   ON WAREHOUSE NAMASTE_WH TO ROLE DE_ROLE;
GRANT CREATE DATABASE  ON ACCOUNT              TO ROLE DE_ROLE;
GRANT EXECUTE TASK     ON ACCOUNT              TO ROLE DE_ROLE;

-- ---------------------------------------------------------
-- 5. Data layers (medallion architecture)
--    Everything is created by DE_ROLE, so it owns all objects
-- ---------------------------------------------------------
USE ROLE DE_ROLE;
USE WAREHOUSE NAMASTE_WH;

CREATE DATABASE IF NOT EXISTS NAMASTEMART;

CREATE SCHEMA IF NOT EXISTS NAMASTEMART.RAW;    -- Bronze: source data exactly as loaded
CREATE SCHEMA IF NOT EXISTS NAMASTEMART.CLEAN;  -- Silver: deduplicated, typed, validated (dbt staging/intermediate)
CREATE SCHEMA IF NOT EXISTS NAMASTEMART.MARTS;  -- Gold: star schema for analytics (dbt marts)

-- Verification
SHOW SCHEMAS IN DATABASE NAMASTEMART;
