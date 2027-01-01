-- =========================================================
-- End-to-End Project: dbt x Snowflake
-- Step 02 - Stages & file formats
-- Land the source files, then inspect them before loading.
-- =========================================================
USE ROLE DE_ROLE;
USE WAREHOUSE NAMASTE_WH;
USE SCHEMA NAMASTEMART.RAW;

-- ---------------------------------------------------------
-- 1. File formats: how Snowflake parses CSV and JSON sources
-- ---------------------------------------------------------
CREATE OR REPLACE FILE FORMAT CSV_FF
  TYPE                         = CSV
  SKIP_HEADER                  = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF                      = ('', 'NULL')
  EMPTY_FIELD_AS_NULL          = TRUE;

CREATE OR REPLACE FILE FORMAT JSON_FF
  TYPE = JSON;

-- ---------------------------------------------------------
-- 2. Internal stage: landing zone for source files
-- ---------------------------------------------------------
CREATE OR REPLACE STAGE LANDING
  DIRECTORY = (ENABLE = TRUE)
  COMMENT   = 'Daily file drops from the NamasteMart source systems';

-- Upload the day-1 files into @LANDING (Snowsight: + Files, or SnowSQL PUT)

-- ---------------------------------------------------------
-- 3. Inventory: which files have landed?
-- ---------------------------------------------------------
LIST @LANDING;

-- ---------------------------------------------------------
-- 4. Query a staged file directly, before any load
-- ---------------------------------------------------------
SELECT $1, $2, $3, $4, $5, $6, $7
FROM @LANDING/orders_20261101.csv (FILE_FORMAT => 'CSV_FF')
LIMIT 10;

-- ---------------------------------------------------------
-- 5. Lineage metadata: source file and line number for every row
-- ---------------------------------------------------------
SELECT METADATA$FILENAME        AS file_name,
       METADATA$FILE_ROW_NUMBER AS line_no,
       $1                       AS order_id,
       $3                       AS order_ts,
       $4                       AS status
FROM @LANDING (FILE_FORMAT => 'CSV_FF', PATTERN => '.*orders_.*[.]csv')
LIMIT 10;

-- ---------------------------------------------------------
-- 6. Pre-load profiling: row count per order status
-- ---------------------------------------------------------
SELECT $4       AS status,
       COUNT(*) AS row_count
FROM @LANDING/orders_20261101.csv (FILE_FORMAT => 'CSV_FF')
GROUP BY $4
ORDER BY row_count DESC;

-- ---------------------------------------------------------
-- 7. Semi-structured data: each JSON record is read as one VARIANT
-- ---------------------------------------------------------
SELECT $1
FROM @LANDING/events_20261101.json (FILE_FORMAT => 'JSON_FF')
LIMIT 5;
