
-- =============================================================
-- Project: NamasteMart Data Engineering
-- Chapter 11: Data Quality Checks and Data Masking
-- Description: Validate data integrity and protect sensitive data
-- Platform: Snowflake
-- Topics: Data Quality, RBAC, Dynamic Data Masking
-- =============================================================


-- -------------------------------------------------------------
-- 1. Set the working schema
-- -------------------------------------------------------------

USE SCHEMA NAMASTEMART.MARTS;


-- -------------------------------------------------------------
-- 2. Create a centralized data quality monitoring view
-- Each validation returns the number of records violating
-- a specific business or data integrity rule.
-- A result of zero indicates that the check passed.
-- -------------------------------------------------------------

CREATE OR REPLACE VIEW DQ_CHECKS AS

-- Check for orders referencing non-existent customers
SELECT
    'orders without customer' AS check_name,
    COUNT(*) AS failed_rows

FROM CLEAN.ORDERS AS orders

LEFT JOIN CLEAN.CUSTOMERS AS customers
    ON orders.customer_id = customers.customer_id

WHERE customers.customer_id IS NULL


UNION ALL


-- Check for orders without associated order items
SELECT
    'orders without items',
    COUNT(*)

FROM CLEAN.ORDERS AS orders

WHERE NOT EXISTS (
    SELECT 1
    FROM CLEAN.ORDER_ITEMS AS items
    WHERE items.order_id = orders.order_id
)


UNION ALL


-- Check for order items referencing non-existent orders
SELECT
    'items without order',
    COUNT(*)

FROM CLEAN.ORDER_ITEMS AS items

LEFT JOIN CLEAN.ORDERS AS orders
    ON items.order_id = orders.order_id

WHERE orders.order_id IS NULL


UNION ALL


-- Check for order items referencing non-existent products
SELECT
    'items without product',
    COUNT(*)

FROM CLEAN.ORDER_ITEMS AS items

LEFT JOIN CLEAN.PRODUCTS AS products
    ON items.product_id = products.product_id

WHERE products.product_id IS NULL


UNION ALL


-- Detect duplicate order identifiers
SELECT
    'duplicate order ids',
    COUNT(*) - COUNT(DISTINCT order_id)

FROM CLEAN.ORDERS


UNION ALL


-- Identify zero or negative order line amounts
SELECT
    'zero or negative amounts',
    COUNT(*)

FROM CLEAN.ORDER_ITEMS

WHERE line_amount <= 0


UNION ALL


-- Identify orders with timestamps in the future
SELECT
    'orders in the future',
    COUNT(*)

FROM CLEAN.ORDERS

WHERE order_ts > CURRENT_TIMESTAMP()


UNION ALL


-- Validate customer email address formats
SELECT
    'invalid emails',
    COUNT(*)

FROM CLEAN.CUSTOMERS

WHERE NOT RLIKE(
    email,
    '^[^@ ]+@[^@ ]+[.][a-z]+$'
)


UNION ALL


-- Detect customers with multiple active dimension records
SELECT
    'more than one current version',
    COUNT(*)

FROM (
    SELECT customer_id

    FROM DIM_CUSTOMER

    WHERE is_current

    GROUP BY customer_id

    HAVING COUNT(*) > 1
)


UNION ALL


-- Detect inconsistencies between the fact table
-- and the current order status in the cleaned layer
SELECT
    'fact status out of sync',
    COUNT(*)

FROM FACT_SALES AS facts

INNER JOIN CLEAN.ORDERS AS orders
    ON facts.order_id = orders.order_id

WHERE facts.status <> orders.status;


-- -------------------------------------------------------------
-- 3. Execute all data quality checks
-- Display the number of failed records for each validation.
-- -------------------------------------------------------------

SELECT *
FROM DQ_CHECKS;


-- -------------------------------------------------------------
-- 4. Display only failed data quality validations
-- Filters out checks that currently return zero errors.
-- -------------------------------------------------------------

SELECT *
FROM DQ_CHECKS

WHERE failed_rows > 0;


-- -------------------------------------------------------------
-- 5. Investigate inconsistencies in the sales fact table
-- Identify orders whose status differs from the cleaned layer.
-- -------------------------------------------------------------

SELECT
    facts.order_id,
    facts.order_item_id,
    facts.status AS fact_status,
    orders.status AS clean_status

FROM FACT_SALES AS facts

INNER JOIN CLEAN.ORDERS AS orders
    ON facts.order_id = orders.order_id

WHERE facts.status <> orders.status;


-- -------------------------------------------------------------
-- 6. Rebuild the sales fact table to synchronize order statuses
-- Recreate the analytical dataset using the latest cleaned data.
-- -------------------------------------------------------------

CREATE OR REPLACE TABLE FACT_SALES AS

SELECT
    items.order_item_id,
    items.order_id,
    TO_NUMBER(
        TO_CHAR(orders.order_date, 'YYYYMMDD')
    ) AS date_key,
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
-- 7. Re-run data quality checks after remediation
-- Confirm whether the identified inconsistencies were resolved.
-- -------------------------------------------------------------

SELECT *
FROM DQ_CHECKS

WHERE failed_rows > 0;


-- =============================================================
-- SECTION 2: ROLE-BASED ACCESS CONTROL (RBAC)
-- =============================================================


-- -------------------------------------------------------------
-- 8. Create an analyst role
-- Configure read-only access to the MARTS analytical layer.
-- -------------------------------------------------------------

USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS ANALYST_ROLE;


-- Assign the analyst role to the current user
SET current_user_name = CURRENT_USER();

GRANT ROLE ANALYST_ROLE
TO USER IDENTIFIER($current_user_name);


-- Grant warehouse access
GRANT USAGE ON WAREHOUSE NAMASTE_WH
TO ROLE ANALYST_ROLE;


-- Grant database access
GRANT USAGE ON DATABASE NAMASTEMART
TO ROLE ANALYST_ROLE;


-- Grant schema access
GRANT USAGE ON SCHEMA NAMASTEMART.MARTS
TO ROLE ANALYST_ROLE;


-- Grant read access to existing MARTS tables
GRANT SELECT ON ALL TABLES IN SCHEMA NAMASTEMART.MARTS
TO ROLE ANALYST_ROLE;


-- =============================================================
-- SECTION 3: DYNAMIC DATA MASKING
-- =============================================================


-- -------------------------------------------------------------
-- 9. Grant masking policy privileges to the Data Engineering role
-- Allow the role to create and apply masking policies.
-- -------------------------------------------------------------

GRANT CREATE MASKING POLICY
ON SCHEMA NAMASTEMART.MARTS
TO ROLE DE_ROLE;


GRANT APPLY MASKING POLICY
ON ACCOUNT
TO ROLE DE_ROLE;


-- -------------------------------------------------------------
-- 10. Create an email masking policy
-- Authorized Data Engineers and Account Administrators
-- can access the original email addresses.
-- Other roles receive partially masked email values.
-- -------------------------------------------------------------

USE ROLE DE_ROLE;


CREATE OR REPLACE MASKING POLICY EMAIL_MASK

AS (email_value STRING)

RETURNS STRING ->

    CASE

        WHEN CURRENT_ROLE() IN (
            'DE_ROLE',
            'ACCOUNTADMIN'
        )
        THEN email_value

        ELSE REGEXP_REPLACE(
            email_value,
            '^[^@]+',
            '*****'
        )

    END;


-- -------------------------------------------------------------
-- 11. Apply the masking policy to the customer dimension
-- Protect the email column while keeping other attributes visible.
-- -------------------------------------------------------------

ALTER TABLE DIM_CUSTOMER

MODIFY COLUMN email

SET MASKING POLICY EMAIL_MASK;


-- -------------------------------------------------------------
-- 12. Validate email visibility using the Data Engineer role
-- The original email addresses should remain visible.
-- -------------------------------------------------------------

SELECT
    customer_id,
    full_name,
    email,
    city

FROM DIM_CUSTOMER

WHERE is_current

ORDER BY customer_id

LIMIT 5;


-- -------------------------------------------------------------
-- 13. Validate email masking using the Analyst role
-- Email addresses should be partially masked.
-- Other customer attributes remain accessible.
-- -------------------------------------------------------------

USE ROLE ANALYST_ROLE;


SELECT
    customer_id,
    full_name,
    email,
    city

FROM DIM_CUSTOMER

WHERE is_current

ORDER BY customer_id

LIMIT 5;


-- -------------------------------------------------------------
-- 14. Restore the Data Engineering role
-- -------------------------------------------------------------

USE ROLE DE_ROLE;


-- =============================================================
-- END OF CHAPTER 11
-- Data Quality, RBAC and Dynamic Data Masking
-- =============================================================
