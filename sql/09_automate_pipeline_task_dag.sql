
-- =============================================================
-- Project: NamasteMart Data Engineering
-- Chapter 09: Automating the ETL Pipeline with Snowflake Tasks
-- Description: Build and orchestrate an automated Task DAG
-- Platform: Snowflake
-- Schedule: Daily at 06:00 AM (Asia/Kolkata)
-- =============================================================


-- -------------------------------------------------------------
-- 1. Set the working schema
-- -------------------------------------------------------------

USE SCHEMA NAMASTEMART.RAW;


-- -------------------------------------------------------------
-- 2. Create the root task: RAW data ingestion
-- Loads incoming CSV and JSON files from the LANDING stage.
-- Runs automatically every day at 06:00 AM IST.
-- -------------------------------------------------------------

CREATE OR REPLACE TASK T_LOAD_RAW
    WAREHOUSE = NAMASTE_WH
    SCHEDULE = 'USING CRON 0 6 * * * Asia/Kolkata'
AS
EXECUTE IMMEDIATE $$
BEGIN

    -- Load customer records
    COPY INTO CUSTOMERS
    FROM @LANDING
    PATTERN = '.*customers_.*[.]csv'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_FF');

    -- Load product records
    COPY INTO PRODUCTS
    FROM @LANDING
    PATTERN = '.*products_.*[.]csv'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_FF');

    -- Load order records
    COPY INTO ORDERS
    FROM @LANDING
    PATTERN = '.*orders_.*[.]csv'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_FF')
    ON_ERROR = CONTINUE;

    -- Load order item records
    COPY INTO ORDER_ITEMS
    FROM @LANDING
    PATTERN = '.*order_items_.*[.]csv'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_FF')
    ON_ERROR = CONTINUE;

    -- Load customer activity events
    COPY INTO EVENTS
    FROM @LANDING
    PATTERN = '.*events_.*[.]json'
    FILE_FORMAT = (FORMAT_NAME = 'JSON_FF');

END;
$$;


-- -------------------------------------------------------------
-- 3. Create the sales cleaning task
-- Processes orders, order items and customer events.
-- Starts automatically after the RAW ingestion task.
-- -------------------------------------------------------------

CREATE OR REPLACE TASK T_CLEAN_SALES
    WAREHOUSE = NAMASTE_WH
    AFTER T_LOAD_RAW
AS
EXECUTE IMMEDIATE $$
BEGIN

    -- Deduplicate orders and apply incremental updates
    MERGE INTO CLEAN.ORDERS AS target
    USING (
        SELECT
            order_id,
            customer_id,
            order_ts,
            order_ts::DATE AS order_date,
            status,
            payment_method,
            shipping_city,
            updated_at
        FROM ORDERS_STREAM
        QUALIFY ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY updated_at DESC
        ) = 1
    ) AS source

    ON target.order_id = source.order_id

    WHEN MATCHED
        AND source.updated_at > target.updated_at
    THEN UPDATE SET
        status = source.status,
        updated_at = source.updated_at

    WHEN NOT MATCHED
    THEN INSERT (
        order_id,
        customer_id,
        order_ts,
        order_date,
        status,
        payment_method,
        shipping_city,
        updated_at
    )
    VALUES (
        source.order_id,
        source.customer_id,
        source.order_ts,
        source.order_date,
        source.status,
        source.payment_method,
        source.shipping_city,
        source.updated_at
    );


    -- Transform order items and calculate line revenue
    INSERT INTO CLEAN.ORDER_ITEMS
    SELECT
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_pct,
        ROUND(
            quantity * unit_price * (1 - discount_pct / 100),
            2
        )
    FROM ORDER_ITEMS_STREAM;


    -- Extract structured attributes from JSON events
    INSERT INTO CLEAN.EVENTS
    SELECT
        v:event_id::STRING,
        v:event_ts::TIMESTAMP_NTZ,
        v:event_type::STRING,
        v:session_id::STRING,
        v:page::STRING,
        v:user.customer_id::NUMBER,
        v:user.device.type::STRING,
        v:user.device.os::STRING,
        v:order_id::NUMBER
    FROM EVENTS_STREAM;

END;
$$;


-- -------------------------------------------------------------
-- 4. Create the master data cleaning task
-- Processes customer and product master data.
-- Runs in parallel with T_CLEAN_SALES.
-- -------------------------------------------------------------

CREATE OR REPLACE TASK T_CLEAN_MASTER
    WAREHOUSE = NAMASTE_WH
    AFTER T_LOAD_RAW
AS
EXECUTE IMMEDIATE $$
BEGIN

    -- Standardize customer records and handle changes
    MERGE INTO CLEAN.CUSTOMERS AS target

    USING (
        SELECT
            customer_id,
            first_name,
            last_name,
            first_name || ' ' || last_name AS full_name,
            LOWER(email) AS email,
            SPLIT_PART(email, '@', 2) AS email_domain,
            phone,
            city,
            state,
            signup_date,
            updated_at
        FROM CUSTOMERS_STREAM
        QUALIFY ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY updated_at DESC
        ) = 1
    ) AS source

    ON target.customer_id = source.customer_id

    WHEN MATCHED
        AND source.updated_at > target.updated_at
    THEN UPDATE SET
        email = source.email,
        email_domain = source.email_domain,
        phone = source.phone,
        city = source.city,
        state = source.state,
        updated_at = source.updated_at

    WHEN NOT MATCHED
    THEN INSERT VALUES (
        source.customer_id,
        source.first_name,
        source.last_name,
        source.full_name,
        source.email,
        source.email_domain,
        source.phone,
        source.city,
        source.state,
        source.signup_date,
        source.updated_at
    );


    -- Synchronize product information
    MERGE INTO CLEAN.PRODUCTS AS target

    USING PRODUCTS_STREAM AS source

    ON target.product_id = source.product_id

    WHEN MATCHED
        AND source.updated_at > target.updated_at
    THEN UPDATE SET
        unit_price = source.unit_price,
        updated_at = source.updated_at

    WHEN NOT MATCHED
    THEN INSERT VALUES (
        source.product_id,
        source.product_name,
        source.category,
        source.brand,
        source.unit_price,
        source.updated_at
    );

END;
$$;


-- -------------------------------------------------------------
-- 5. Create dimension tables task
-- Updates customer and product dimensions.
-- Customer dimension implements Slowly Changing Dimension Type 2.
-- -------------------------------------------------------------

CREATE OR REPLACE TASK T_DIMENSIONS
    WAREHOUSE = NAMASTE_WH
    AFTER T_CLEAN_MASTER
AS
EXECUTE IMMEDIATE $$
BEGIN

    -- Maintain historical customer records (SCD Type 2)
    MERGE INTO MARTS.DIM_CUSTOMER AS target

    USING (
        SELECT
            staging.customer_id AS merge_key,
            staging.*
        FROM MARTS.STG_CUSTOMER AS staging

        UNION ALL

        SELECT
            NULL AS merge_key,
            staging.*
        FROM MARTS.STG_CUSTOMER AS staging

        JOIN MARTS.DIM_CUSTOMER AS dimension
            ON dimension.customer_id = staging.customer_id
            AND dimension.is_current
            AND dimension.hash_diff <> staging.hash_diff

    ) AS source

    ON target.customer_id = source.merge_key
       AND target.is_current

    WHEN MATCHED
        AND target.hash_diff <> source.hash_diff
    THEN UPDATE SET
        valid_to = source.updated_at,
        is_current = FALSE

    WHEN NOT MATCHED
    THEN INSERT (
        customer_id,
        full_name,
        email,
        city,
        state,
        hash_diff,
        valid_from,
        valid_to,
        is_current
    )
    VALUES (
        source.customer_id,
        source.full_name,
        source.email,
        source.city,
        source.state,
        source.hash_diff,
        source.updated_at,
        '9999-12-31',
        TRUE
    );


    -- Synchronize product dimension
    MERGE INTO MARTS.DIM_PRODUCT AS target

    USING CLEAN.PRODUCTS AS source

    ON target.product_id = source.product_id

    WHEN MATCHED
        AND target.list_price <> source.unit_price
    THEN UPDATE SET
        list_price = source.unit_price

    WHEN NOT MATCHED
    THEN INSERT VALUES (
        source.product_id,
        source.product_name,
        source.category,
        source.brand,
        source.unit_price
    );

END;
$$;


-- -------------------------------------------------------------
-- 6. Create the final fact table task
-- Waits for both sales cleaning and dimension processing.
-- Builds the FACT_SALES analytical table.
-- -------------------------------------------------------------

CREATE OR REPLACE TASK T_FACT_SALES
    WAREHOUSE = NAMASTE_WH
    AFTER T_CLEAN_SALES, T_DIMENSIONS
AS

CREATE OR REPLACE TABLE MARTS.FACT_SALES AS

SELECT
    items.order_item_id,
    items.order_id,
    TO_NUMBER(TO_CHAR(orders.order_date, 'YYYYMMDD')) AS date_key,
    orders.customer_id,
    items.product_id,
    orders.order_ts,
    orders.status,
    orders.payment_method,
    items.quantity,
    items.unit_price,
    items.discount_pct,
    items.line_amount

FROM CLEAN.ORDER_ITEMS AS items

INNER JOIN CLEAN.ORDERS AS orders
    ON items.order_id = orders.order_id;


-- -------------------------------------------------------------
-- 7. Inspect the task configuration
-- Tasks are created in a suspended state by default.
-- -------------------------------------------------------------

SHOW TASKS
    ->> SELECT
            "name",
            "state",
            "schedule",
            "predecessors"
        FROM $1;


-- -------------------------------------------------------------
-- 8. Activate the complete task dependency graph
-- Enables the root task and its dependent tasks.
-- -------------------------------------------------------------

SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('T_LOAD_RAW');


-- -------------------------------------------------------------
-- 9. Verify incoming files in the landing stage
-- -------------------------------------------------------------

LIST @LANDING;


-- -------------------------------------------------------------
-- 10. Trigger the pipeline manually
-- Starts execution without waiting for the scheduled time.
-- -------------------------------------------------------------

EXECUTE TASK T_LOAD_RAW;


-- -------------------------------------------------------------
-- 11. Monitor task execution history
-- Display timestamps using India Standard Time.
-- -------------------------------------------------------------

ALTER SESSION SET TIMEZONE = 'Asia/Kolkata';

SELECT
    name,
    state,
    scheduled_time,
    completed_time,
    DATEDIFF(
        MILLISECOND,
        query_start_time,
        completed_time
    ) / 1000 AS execution_seconds

FROM TABLE(
    INFORMATION_SCHEMA.TASK_HISTORY(
        SCHEDULED_TIME_RANGE_START =>
            DATEADD(HOUR, -1, CURRENT_TIMESTAMP())
    )
)

WHERE database_name = 'NAMASTEMART'

ORDER BY scheduled_time, name;


-- -------------------------------------------------------------
-- 12. Analyze daily sales performance
-- Calculate the number of orders and total revenue per day.
-- Exclude cancelled orders.
-- -------------------------------------------------------------

SELECT
    date_dimension.full_date,
    COUNT(DISTINCT sales.order_id) AS total_orders,
    SUM(sales.line_amount) AS total_revenue

FROM MARTS.FACT_SALES AS sales

INNER JOIN MARTS.DIM_DATE AS date_dimension
    ON sales.date_key = date_dimension.date_key

WHERE sales.status <> 'CANCELLED'

GROUP BY date_dimension.full_date

ORDER BY date_dimension.full_date;


-- -------------------------------------------------------------
-- 13. Analyze order distribution by status
-- -------------------------------------------------------------

SELECT
    status,
    COUNT(*) AS total_orders

FROM CLEAN.ORDERS

GROUP BY status

ORDER BY total_orders DESC;


-- -------------------------------------------------------------
-- 14. Suspend the scheduled pipeline
-- Useful when pausing automated executions during development.
-- -------------------------------------------------------------

ALTER TASK T_LOAD_RAW SUSPEND;


-- =============================================================
-- END OF CHAPTER 09
-- Snowflake Task DAG - Automated ETL Pipeline
-- =============================================================
