-- ============================================================================
-- snowflake_setup.sql
-- Run this ONCE in a Snowflake worksheet (Snowsight) before using dbt.
-- It creates a dedicated role, warehouse, database and grants, following the
-- principle of least privilege rather than running everything as ACCOUNTADMIN.
-- Paste the whole thing in and click "Run All".
-- ============================================================================

USE ROLE ACCOUNTADMIN;

-- 1) A role specifically for transformations (so we are not using ACCOUNTADMIN)
CREATE ROLE IF NOT EXISTS TRANSFORMER;

-- 2) A small, auto-suspending warehouse to keep the free trial credits alive.
--    auto_suspend = 60s means it powers down after a minute of inactivity.
CREATE WAREHOUSE IF NOT EXISTS TRANSFORMING
  WAREHOUSE_SIZE      = XSMALL
  AUTO_SUSPEND        = 60
  AUTO_RESUME         = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT             = 'Warehouse for dbt transformations';

-- 3) The database dbt will write all models into.
CREATE DATABASE IF NOT EXISTS ANALYTICS;

-- 4) Grants for the TRANSFORMER role.
GRANT USAGE         ON WAREHOUSE TRANSFORMING TO ROLE TRANSFORMER;
GRANT USAGE         ON DATABASE  ANALYTICS    TO ROLE TRANSFORMER;
GRANT CREATE SCHEMA ON DATABASE  ANALYTICS    TO ROLE TRANSFORMER;
GRANT ALL          ON ALL SCHEMAS    IN DATABASE ANALYTICS TO ROLE TRANSFORMER;
GRANT ALL          ON FUTURE SCHEMAS IN DATABASE ANALYTICS TO ROLE TRANSFORMER;

-- 5) Read access to the built-in TPC-H sample data (our source).
--    On most trial accounts SNOWFLAKE_SAMPLE_DATA already exists and is shared.
--    This grant makes sure TRANSFORMER can read it. If the database does not
--    exist, see the README note about getting the sample data share.
GRANT IMPORTED PRIVILEGES ON DATABASE SNOWFLAKE_SAMPLE_DATA TO ROLE TRANSFORMER;

-- 6) Give your own user the new role so dbt (logging in as you) can use it.
SET my_user = CURRENT_USER();
GRANT ROLE TRANSFORMER TO USER IDENTIFIER($my_user);

-- 7) Quick sanity check that the sample data is reachable.
USE ROLE TRANSFORMER;
USE WAREHOUSE TRANSFORMING;
SELECT COUNT(*) AS lineitem_rows
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM;   -- expect ~6,001,215
