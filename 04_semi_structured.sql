-- =========================================================
-- End-to-End Project: dbt x Snowflake
-- Step 04 - Semi-structured data (VARIANT, FLATTEN)
-- Explore raw JSON events, then build typed CLEAN (silver)
-- tables from them.
-- =========================================================
USE ROLE DE_ROLE;
USE WAREHOUSE NAMASTE_WH;
USE SCHEMA NAMASTEMART.RAW;

-- ---------------------------------------------------------
-- 1. Explore: navigate JSON with colon/dot paths, cast with ::
-- ---------------------------------------------------------
SELECT v:event_id::STRING          AS event_id,
       v:event_type::STRING        AS event_type,
       v:user.customer_id::NUMBER  AS customer_id,
       v:user.device.type::STRING  AS device_type,
       v:items                     AS items
FROM EVENTS
LIMIT 10;

-- ---------------------------------------------------------
-- 2. Profile: number of events per type
-- ---------------------------------------------------------
SELECT v:event_type::STRING AS event_type,
       COUNT(*)             AS events
FROM EVENTS
GROUP BY 1
ORDER BY events DESC;

-- ---------------------------------------------------------
-- 3. FLATTEN: one row per element of the items array
-- ---------------------------------------------------------
SELECT e.v:event_id::STRING   AS event_id,
       e.v:event_type::STRING AS event_type,
       i.index                AS item_no,
       i.value:product_id::NUMBER AS product_id,
       i.value:qty::NUMBER        AS qty
FROM EVENTS e,
     LATERAL FLATTEN(INPUT => e.v:items) i
LIMIT 10;

-- ---------------------------------------------------------
-- 4. CLEAN.EVENTS: typed columns extracted from the JSON
-- ---------------------------------------------------------
CREATE OR REPLACE TABLE NAMASTEMART.CLEAN.EVENTS AS
SELECT v:event_id::STRING          AS event_id,
       v:event_ts::TIMESTAMP_NTZ   AS event_ts,
       v:event_type::STRING        AS event_type,
       v:session_id::STRING        AS session_id,
       v:page::STRING              AS page,
       v:user.customer_id::NUMBER  AS customer_id,
       v:user.device.type::STRING  AS device_type,
       v:user.device.os::STRING    AS device_os,
       v:order_id::NUMBER          AS order_id
FROM EVENTS;

-- ---------------------------------------------------------
-- 5. CLEAN.EVENT_ITEMS: flattened items (first attempt)
--    This fails on malformed quantities, see step 6
-- ---------------------------------------------------------
CREATE OR REPLACE TABLE NAMASTEMART.CLEAN.EVENT_ITEMS AS
SELECT e.v:event_id::STRING   AS event_id,
       e.v:event_type::STRING AS event_type,
       i.value:product_id::NUMBER AS product_id,
       i.value:qty::NUMBER        AS qty
FROM EVENTS e,
     LATERAL FLATTEN(INPUT => e.v:items) i;

-- ---------------------------------------------------------
-- 6. Debug: locate the items whose quantity cannot be cast
-- ---------------------------------------------------------
SELECT e.v:event_id::STRING   AS event_id,
       e.v:event_type::STRING AS event_type,
       e.v:order_id::NUMBER   AS order_id,
       i.value                AS item
FROM EVENTS e,
     LATERAL FLATTEN(INPUT => e.v:items) i
WHERE TRY_TO_NUMBER(i.value:qty::STRING) IS NULL;

-- ---------------------------------------------------------
-- 7. Fix: TRY_TO_NUMBER returns NULL instead of raising an error
-- ---------------------------------------------------------
CREATE OR REPLACE TABLE NAMASTEMART.CLEAN.EVENT_ITEMS AS
SELECT e.v:event_id::STRING   AS event_id,
       e.v:event_type::STRING AS event_type,
       i.value:product_id::NUMBER           AS product_id,
       TRY_TO_NUMBER(i.value:qty::STRING)   AS qty
FROM EVENTS e,
     LATERAL FLATTEN(INPUT => e.v:items) i;

-- Data-quality check: how many quantities could not be parsed?
SELECT event_type,
       COUNT(*)                AS item_rows,
       SUM(qty)                AS units,
       COUNT_IF(qty IS NULL)   AS bad_qty
FROM NAMASTEMART.CLEAN.EVENT_ITEMS
GROUP BY event_type;

-- ---------------------------------------------------------
-- 8. Analytics: sessions and conversion rate per device
-- ---------------------------------------------------------
SELECT device_type,
       COUNT(DISTINCT session_id)                                   AS sessions,
       COUNT(*)                                                     AS events,
       ROUND(events / sessions, 1)                                  AS events_per_session,
       COUNT(DISTINCT IFF(event_type = 'purchase', session_id, NULL)) AS purchase_sessions,
       ROUND(purchase_sessions * 100 / sessions, 1)                 AS conversion_pct
FROM NAMASTEMART.CLEAN.EVENTS
GROUP BY device_type
ORDER BY sessions DESC;
