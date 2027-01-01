-- =========================================================
-- End-to-End Project: dbt x Snowflake
-- Step 07 - SCD Type 2 customer dimension with MERGE
-- Tracks attribute changes over time: each change expires
-- the old row and inserts a new current row.
-- =========================================================
USE ROLE DE_ROLE;
USE WAREHOUSE NAMASTE_WH;
USE SCHEMA NAMASTEMART.MARTS;

-- ---------------------------------------------------------
-- 1. DIM_CUSTOMER: keeps full history
--    (valid_from, valid_to, is_current, plus a surrogate key)
-- ---------------------------------------------------------
CREATE OR REPLACE TABLE DIM_CUSTOMER (
  customer_key NUMBER AUTOINCREMENT START 1 INCREMENT 1 ORDER,
  customer_id  NUMBER,
  full_name    STRING,
  email        STRING,
  city         STRING,
  state        STRING,
  hash_diff    NUMBER,
  valid_from   TIMESTAMP_NTZ,
  valid_to     TIMESTAMP_NTZ,
  is_current   BOOLEAN
);

-- ---------------------------------------------------------
-- 2. STG_CUSTOMER: tracked columns plus one hash for change detection
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW STG_CUSTOMER AS
SELECT customer_id, full_name, email, city, state,
       HASH(full_name, email, city, state) AS hash_diff,
       updated_at
FROM CLEAN.CUSTOMERS;

-- ---------------------------------------------------------
-- 3. Initial SCD2 MERGE
--    Branch 1 (merge_key = customer_id): matches current rows,
--             expires them when the hash differs.
--    Branch 2 (merge_key = NULL): never matches, so it inserts
--             the new version of each changed customer.
-- ---------------------------------------------------------
MERGE INTO DIM_CUSTOMER d
USING (
  SELECT s.customer_id AS merge_key, s.* FROM STG_CUSTOMER s
  UNION ALL
  SELECT NULL AS merge_key, s.* FROM STG_CUSTOMER s
  JOIN DIM_CUSTOMER d
    ON d.customer_id = s.customer_id AND d.is_current AND d.hash_diff <> s.hash_diff
) s
ON d.customer_id = s.merge_key AND d.is_current
WHEN MATCHED AND d.hash_diff <> s.hash_diff THEN
  UPDATE SET valid_to = s.updated_at, is_current = FALSE
WHEN NOT MATCHED THEN
  INSERT (customer_id, full_name, email, city, state, hash_diff, valid_from, valid_to, is_current)
  VALUES (s.customer_id, s.full_name, s.email, s.city, s.state, s.hash_diff,
          s.updated_at, '9999-12-31', TRUE);

SELECT * FROM DIM_CUSTOMER ORDER BY customer_key LIMIT 5;

-- ---------------------------------------------------------
-- 4. Simulate a change: customer 1007 (Meera) moves
--    from Delhi to Bengaluru
-- ---------------------------------------------------------
UPDATE CLEAN.CUSTOMERS
SET city = 'Bengaluru', state = 'Karnataka', updated_at = '2026-11-01 14:00:00'
WHERE customer_id = 1007;

-- ---------------------------------------------------------
-- 5. Re-run the same MERGE: old row expired, new row inserted
-- ---------------------------------------------------------
MERGE INTO DIM_CUSTOMER d
USING (
  SELECT s.customer_id AS merge_key, s.* FROM STG_CUSTOMER s
  UNION ALL
  SELECT NULL AS merge_key, s.* FROM STG_CUSTOMER s
  JOIN DIM_CUSTOMER d
    ON d.customer_id = s.customer_id AND d.is_current AND d.hash_diff <> s.hash_diff
) s
ON d.customer_id = s.merge_key AND d.is_current
WHEN MATCHED AND d.hash_diff <> s.hash_diff THEN
  UPDATE SET valid_to = s.updated_at, is_current = FALSE
WHEN NOT MATCHED THEN
  INSERT (customer_id, full_name, email, city, state, hash_diff, valid_from, valid_to, is_current)
  VALUES (s.customer_id, s.full_name, s.email, s.city, s.state, s.hash_diff,
          s.updated_at, '9999-12-31', TRUE);

SELECT customer_key, customer_id, full_name, city, valid_from, valid_to, is_current
FROM DIM_CUSTOMER
WHERE customer_id = 1007
ORDER BY valid_from;

-- ---------------------------------------------------------
-- 6. Idempotency: a third run with no changes does nothing
-- ---------------------------------------------------------
MERGE INTO DIM_CUSTOMER d
USING (
  SELECT s.customer_id AS merge_key, s.* FROM STG_CUSTOMER s
  UNION ALL
  SELECT NULL AS merge_key, s.* FROM STG_CUSTOMER s
  JOIN DIM_CUSTOMER d
    ON d.customer_id = s.customer_id AND d.is_current AND d.hash_diff <> s.hash_diff
) s
ON d.customer_id = s.merge_key AND d.is_current
WHEN MATCHED AND d.hash_diff <> s.hash_diff THEN
  UPDATE SET valid_to = s.updated_at, is_current = FALSE
WHEN NOT MATCHED THEN
  INSERT (customer_id, full_name, email, city, state, hash_diff, valid_from, valid_to, is_current)
  VALUES (s.customer_id, s.full_name, s.email, s.city, s.state, s.hash_diff,
          s.updated_at, '9999-12-31', TRUE);

-- ---------------------------------------------------------
-- 7. Point-in-time join: the customer's city when each order was placed
-- ---------------------------------------------------------
SELECT f.order_id, f.order_ts,
       c.city AS city_at_order_time,
       SUM(f.line_amount) AS order_amount
FROM FACT_SALES f
JOIN DIM_CUSTOMER c
  ON c.customer_id = f.customer_id
 AND f.order_ts >= c.valid_from
 AND f.order_ts <  c.valid_to
WHERE f.customer_id = 1007
GROUP BY f.order_id, f.order_ts, c.city
ORDER BY f.order_ts;
