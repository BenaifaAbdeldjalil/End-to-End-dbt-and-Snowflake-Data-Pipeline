
-- =============================================================
-- Project: NamasteMart Data Engineering
-- Chapter 10: Building Automated Data Pipelines with Dynamic Tables
-- Description: Implement automated data transformations and refreshes
-- Platform: Snowflake
-- Refresh Strategy: Target Lag and Incremental Refresh
-- =============================================================


-- -------------------------------------------------------------
-- 1. Set the working schema
-- -------------------------------------------------------------

USE SCHEMA NAMASTEMART.MARTS;


-- -------------------------------------------------------------
-- 2. Create a dynamic table for daily category sales
-- Automatically aggregates sales data by date and product category.
-- Snowflake manages refreshes based on the configured target lag.
-- -------------------------------------------------------------

CREATE OR REPLACE DYNAMIC TABLE DT_DAILY_CATEGORY_SALES
    TARGET_LAG = '1 hour'
    WAREHOUSE = NAMASTE_WH
AS

SELECT
    orders.order_date,
    products.category,
    COUNT(*) AS order_lines,
    SUM(items.quantity) AS units,
    SUM(items.line_amount) AS revenue

FROM CLEAN.ORDERS AS orders

INNER JOIN CLEAN.ORDER_ITEMS AS items
    ON orders.order_id = items.order_id

INNER JOIN CLEAN.PRODUCTS AS products
    ON items.product_id = products.product_id

WHERE orders.status <> 'CANCELLED'

GROUP BY
    orders.order_date,
    products.category;


-- -------------------------------------------------------------
-- 3. Create a dynamic table from raw JSON event data
-- Extracts event attributes and expands nested product arrays.
-- Uses LATERAL FLATTEN to process JSON arrays directly.
-- No separate stream or task is required for this transformation.
-- -------------------------------------------------------------

CREATE OR REPLACE DYNAMIC TABLE NAMASTEMART.CLEAN.DT_EVENT_ITEMS
    TARGET_LAG = '1 hour'
    WAREHOUSE = NAMASTE_WH
AS

SELECT
    events.v:event_id::STRING AS event_id,
    events.v:event_ts::TIMESTAMP_NTZ AS event_ts,
    events.v:event_type::STRING AS event_type,
    items.value:product_id::NUMBER AS product_id,
    TRY_TO_NUMBER(items.value:qty::STRING) AS qty

FROM RAW.EVENTS AS events,

LATERAL FLATTEN(
    INPUT => events.v:items
) AS items;


-- -------------------------------------------------------------
-- 4. Review dynamic table configuration
-- Inspect refresh settings, scheduling status and row counts.
-- -------------------------------------------------------------

SHOW DYNAMIC TABLES IN DATABASE NAMASTEMART

    ->> SELECT
            "name",
            "schema_name",
            "target_lag",
            "refresh_mode",
            "scheduling_state",
            "rows"
        FROM $1;


-- -------------------------------------------------------------
-- 5. Validate daily category sales results
-- Retrieve the latest sales aggregation records.
-- -------------------------------------------------------------

SELECT *
FROM DT_DAILY_CATEGORY_SALES

ORDER BY
    order_date,
    revenue DESC

LIMIT 10;


-- -------------------------------------------------------------
-- 6. Recreate the sales dynamic table using incremental refresh
-- Explicitly configure the refresh mode to INCREMENTAL.
-- Snowflake processes supported changes rather than rebuilding
-- the complete result set during each refresh.
-- -------------------------------------------------------------

CREATE OR REPLACE DYNAMIC TABLE DT_DAILY_CATEGORY_SALES
    TARGET_LAG = '1 hour'
    WAREHOUSE = NAMASTE_WH
    REFRESH_MODE = INCREMENTAL
AS

SELECT
    orders.order_date,
    products.category,
    COUNT(*) AS order_lines,
    SUM(items.quantity) AS units,
    SUM(items.line_amount) AS revenue

FROM CLEAN.ORDERS AS orders

INNER JOIN CLEAN.ORDER_ITEMS AS items
    ON orders.order_id = items.order_id

INNER JOIN CLEAN.PRODUCTS AS products
    ON items.product_id = products.product_id

WHERE orders.status <> 'CANCELLED'

GROUP BY
    orders.order_date,
    products.category;


-- -------------------------------------------------------------
-- 7. Identify a late cancellation in the sales dataset
-- Investigate the highest-value Electronics order lines
-- for November 3, 2026, before updating an order status.
-- -------------------------------------------------------------

SELECT
    orders.order_id,
    orders.order_date,
    orders.status,
    products.category,
    items.line_amount

FROM CLEAN.ORDERS AS orders

INNER JOIN CLEAN.ORDER_ITEMS AS items
    ON orders.order_id = items.order_id

INNER JOIN CLEAN.PRODUCTS AS products
    ON items.product_id = products.product_id

WHERE orders.order_date = '2026-11-03'
    AND products.category = 'Electronics'
    AND orders.status = 'PLACED'

ORDER BY items.line_amount DESC

LIMIT 3;


-- -------------------------------------------------------------
-- 8. Check the existing aggregated sales results
-- Retrieve the Electronics sales summary for November 3, 2026.
-- -------------------------------------------------------------

SELECT *
FROM DT_DAILY_CATEGORY_SALES

WHERE order_date = '2026-11-03'
    AND category = 'Electronics';


-- -------------------------------------------------------------
-- 9. Simulate a late order cancellation
-- Update the order status to CANCELLED.
-- This change should be reflected in the dynamic table
-- after its next successful refresh.
-- -------------------------------------------------------------

UPDATE CLEAN.ORDERS

SET
    status = 'CANCELLED',
    updated_at = '2026-11-03 23:15:00'

WHERE order_id = 502984;


-- -------------------------------------------------------------
-- 10. Trigger a manual dynamic table refresh
-- Execute an immediate refresh instead of waiting
-- for the automatic target lag scheduling.
-- -------------------------------------------------------------

ALTER DYNAMIC TABLE DT_DAILY_CATEGORY_SALES REFRESH;


-- -------------------------------------------------------------
-- 11. Validate the updated sales aggregation
-- Confirm that the cancelled order is no longer included.
-- -------------------------------------------------------------

SELECT *
FROM DT_DAILY_CATEGORY_SALES

WHERE order_date = '2026-11-03'
    AND category = 'Electronics';


-- -------------------------------------------------------------
-- 12. Monitor dynamic table refresh history
-- Review refresh operations and their execution status.
-- -------------------------------------------------------------

SELECT
    name,
    state,
    refresh_action,
    refresh_trigger,
    data_timestamp

FROM TABLE(
    INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
        NAME => 'NAMASTEMART.MARTS.DT_DAILY_CATEGORY_SALES'
    )
)

ORDER BY data_timestamp;


-- -------------------------------------------------------------
-- 13. Suspend dynamic tables when they are not required
-- Temporarily stops automatic refresh operations.
-- Useful for controlling warehouse credit consumption.
-- -------------------------------------------------------------

ALTER DYNAMIC TABLE DT_DAILY_CATEGORY_SALES SUSPEND;

ALTER DYNAMIC TABLE NAMASTEMART.CLEAN.DT_EVENT_ITEMS SUSPEND;


-- =============================================================
-- END OF CHAPTER 10
-- Snowflake Dynamic Tables - Automated Data Transformations
-- =============================================================
