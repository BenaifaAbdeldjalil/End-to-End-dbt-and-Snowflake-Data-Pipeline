
-- =============================================================
-- Project: NamasteMart Data Engineering
-- Chapter 12: Serving the Business
-- Description: Deliver business insights through analytical SQL
-- Platform: Snowflake
-- Topics: Business Intelligence, KPIs, Sales Analytics
-- =============================================================


-- -------------------------------------------------------------
-- 1. Set the working schema
-- -------------------------------------------------------------

USE SCHEMA NAMASTEMART.MARTS;


-- -------------------------------------------------------------
-- 2. Daily revenue analysis and day-over-day growth
-- Calculate daily order volume, total revenue and average
-- order value, together with the percentage change in revenue
-- compared with the previous day.
-- -------------------------------------------------------------

WITH DAILY_SALES AS (

    SELECT
        date_dimension.full_date,
        date_dimension.day_name,

        COUNT(DISTINCT sales.order_id) AS total_orders,

        SUM(sales.line_amount) AS daily_revenue

    FROM FACT_SALES AS sales

    INNER JOIN DIM_DATE AS date_dimension
        ON sales.date_key = date_dimension.date_key

    WHERE sales.status <> 'CANCELLED'

    GROUP BY
        date_dimension.full_date,
        date_dimension.day_name
),

SALES_WITH_PREVIOUS_DAY AS (

    SELECT
        full_date,
        day_name,
        total_orders,
        daily_revenue,

        LAG(daily_revenue) OVER (
            ORDER BY full_date
        ) AS previous_day_revenue

    FROM DAILY_SALES
)

SELECT
    full_date,
    day_name,
    total_orders,
    daily_revenue,

    ROUND(
        daily_revenue / NULLIF(total_orders, 0),
        2
    ) AS average_order_value,

    ROUND(
        (
            daily_revenue - previous_day_revenue
        ) * 100.0 / NULLIF(previous_day_revenue, 0),
        1
    ) AS revenue_change_pct

FROM SALES_WITH_PREVIOUS_DAY

ORDER BY full_date;


-- -------------------------------------------------------------
-- 3. Revenue contribution by product category
-- Identify the categories generating the highest revenue
-- and calculate their percentage contribution to total sales.
-- -------------------------------------------------------------

WITH CATEGORY_REVENUE AS (

    SELECT
        products.category,
        SUM(sales.line_amount) AS category_revenue

    FROM FACT_SALES AS sales

    INNER JOIN DIM_PRODUCT AS products
        ON sales.product_id = products.product_id

    WHERE sales.status <> 'CANCELLED'

    GROUP BY products.category
)

SELECT
    category,
    category_revenue,

    ROUND(
        RATIO_TO_REPORT(category_revenue) OVER () * 100,
        1
    ) AS revenue_share_pct

FROM CATEGORY_REVENUE

ORDER BY category_revenue DESC;


-- -------------------------------------------------------------
-- 4. Top 5 customers by revenue
-- Identify the highest-value customers and display
-- their current city information.
-- -------------------------------------------------------------

SELECT
    customers.full_name,
    customers.city,

    COUNT(DISTINCT sales.order_id) AS total_orders,

    SUM(sales.line_amount) AS total_revenue

FROM FACT_SALES AS sales

INNER JOIN DIM_CUSTOMER AS customers
    ON sales.customer_id = customers.customer_id
    AND customers.is_current

WHERE sales.status <> 'CANCELLED'

GROUP BY
    customers.full_name,
    customers.city

ORDER BY total_revenue DESC

LIMIT 5;


-- -------------------------------------------------------------
-- 5. Payment method analysis
-- Compare order volumes and cancellation rates
-- across the available payment methods.
-- -------------------------------------------------------------

WITH PAYMENT_METRICS AS (

    SELECT
        payment_method,

        COUNT(DISTINCT order_id) AS total_orders,

        COUNT(
            DISTINCT IFF(
                status = 'CANCELLED',
                order_id,
                NULL
            )
        ) AS cancelled_orders

    FROM FACT_SALES

    GROUP BY payment_method
)

SELECT
    payment_method,
    total_orders,
    cancelled_orders,

    ROUND(
        cancelled_orders * 100.0 / NULLIF(total_orders, 0),
        1
    ) AS cancellation_rate_pct

FROM PAYMENT_METRICS

ORDER BY total_orders DESC;


-- -------------------------------------------------------------
-- 6. Website conversion analysis
-- Measure daily website activity using customer event data.
-- Calculate the number of unique sessions and sessions
-- that generated at least one purchase event.
-- -------------------------------------------------------------

WITH DAILY_SESSIONS AS (

    SELECT
        event_ts::DATE AS event_date,

        COUNT(DISTINCT session_id) AS total_sessions,

        COUNT(
            DISTINCT IFF(
                event_type = 'purchase',
                session_id,
                NULL
            )
        ) AS purchase_sessions

    FROM CLEAN.EVENTS

    GROUP BY event_ts::DATE
)

SELECT
    event_date,
    total_sessions,
    purchase_sessions,

    ROUND(
        purchase_sessions * 100.0 / NULLIF(total_sessions, 0),
        1
    ) AS conversion_rate_pct

FROM DAILY_SESSIONS

ORDER BY event_date;


-- -------------------------------------------------------------
-- 7. Customer retention and repeat purchase analysis
-- Identify customers who purchased on multiple distinct days.
-- Calculate the proportion of repeat customers.
-- -------------------------------------------------------------

WITH CUSTOMER_ACTIVITY AS (

    SELECT
        customer_id,

        COUNT(
            DISTINCT date_key
        ) AS active_days

    FROM FACT_SALES

    WHERE status <> 'CANCELLED'

    GROUP BY customer_id
)

SELECT
    COUNT(*) AS total_customers,

    COUNT_IF(
        active_days > 1
    ) AS repeat_customers,

    ROUND(
        COUNT_IF(active_days > 1) * 100.0
        / NULLIF(COUNT(*), 0),
        1
    ) AS repeat_customer_rate_pct

FROM CUSTOMER_ACTIVITY;


-- =============================================================
-- END OF CHAPTER 12
-- NamasteMart - Business Analytics and Reporting
-- =============================================================
