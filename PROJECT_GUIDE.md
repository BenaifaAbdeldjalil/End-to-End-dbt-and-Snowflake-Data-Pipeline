NamasteMart – Project Implementation Guide
End-to-End Data Engineering with Snowflake

This guide explains how to build the NamasteMart data platform from scratch.

The project is divided into 12 chapters. Each chapter introduces a practical Data Engineering concept and builds on the previous implementation.

1. Project Prerequisites

Before starting, prepare the following:

Required tools
Snowflake account.
Snowflake Snowsight.
SQL development environment.
Git and GitHub.
CSV source datasets.
JSON event datasets.
Snowflake resources

The project uses the following resources:

Resource	Name
Database	NAMASTEMART
Warehouse	NAMASTE_WH
Pipeline role	DE_ROLE
RAW schema	NAMASTEMART.RAW
CLEAN schema	NAMASTEMART.CLEAN
MARTS schema	NAMASTEMART.MARTS
Data sources

Prepare five source datasets:

File	Format	Description
customers	CSV	Customer information
products	CSV	Product catalog
orders	CSV	Customer orders
order_items	CSV	Transaction line items
events	JSON	Website clickstream events

Use consistent file names, for example:

text
customers_20261101.csv
products_20261101.csv
orders_20261101.csv
order_items_20261101.csv
events_20261101.json


The example dates are demonstration dates. Use your actual dataset dates when running the project.

2. Chapter 01 – Environment Setup

Objective: Create the Snowflake infrastructure and configure the security model.

Step 1 – Create the pipeline role

Connect using ACCOUNTADMIN.

Create a dedicated role called DE_ROLE.

The pipeline should run with this role instead of using ACCOUNTADMIN for normal operations.

Step 2 – Create the virtual warehouse

Create NAMASTE_WH with:

XSMALL size.
Automatic resume.
Automatic suspension after 60 seconds.
Initially suspended state.
Step 3 – Configure cost management

Create a Resource Monitor called NAMASTE_RM.

Configure:

Monthly quota: 10 credits.
Notification threshold: 80%.
Suspension threshold: 100%.
Step 4 – Create the database and schemas

Create the NAMASTEMART database and its three schemas.

sql
CREATE DATABASE IF NOT EXISTS NAMASTEMART;

CREATE SCHEMA IF NOT EXISTS NAMASTEMART.RAW;

CREATE SCHEMA IF NOT EXISTS NAMASTEMART.CLEAN;

CREATE SCHEMA IF NOT EXISTS NAMASTEMART.MARTS;

Expected result

You should have:

text
NAMASTEMART
    |
    |-- RAW
    |
    |-- CLEAN
    |
    |-- MARTS

Validation
sql
SHOW DATABASES;
SHOW SCHEMAS IN DATABASE NAMASTEMART;
SHOW WAREHOUSES;
SHOW ROLES;

3. Chapter 02 – Stages and File Formats

Objective: Create the landing zone for incoming source files.

Step 1 – Create the CSV file format

Configure:

CSV parsing.
Header skipping.
Optional quotation marks.
NULL handling.
Step 2 – Create the JSON file format

Use Snowflake JSON parsing.

Step 3 – Create the internal stage

Create a stage named LANDING.

Enable the directory table so that staged files can be inspected.

Step 4 – Upload source files

Use Snowsight:

Open the RAW schema.
Navigate to Stages.
Open LANDING.
Upload the source files.

Alternatively, use SnowSQL PUT from your local environment.

Step 5 – Inspect the files

Use LIST to identify available files.

Query staged CSV files directly to inspect their columns before loading them.

Validation
sql
LIST @LANDING;


Check that all five source datasets are available.

4. Chapter 03 – RAW Data Ingestion

Objective: Load source data into Snowflake without applying business transformations.

Step 1 – Create RAW tables

Create one table per source dataset.

Tables:

RAW.CUSTOMERS
RAW.PRODUCTS
RAW.ORDERS
RAW.ORDER_ITEMS
RAW.EVENTS
Step 2 – Load reference data

Use COPY INTO to load customers and products.

Step 3 – Load transactional data

Load orders and order items.

Step 4 – Handle loading errors

Understand the difference between:

Default COPY INTO error handling.
ON_ERROR = CONTINUE.

These are alternative loading demonstrations. Do not execute both as independent production loads without considering Snowflake's file load history.

Step 5 – Inspect rejected rows

Use VALIDATE to investigate failed records.

Step 6 – Load JSON events

Load event files into a VARIANT column.

Step 7 – Reconcile the data

Compare row counts across all RAW tables.

Expected result

All five RAW tables should contain the source records.

5. Chapter 04 – Semi-Structured Data

Objective: Extract structured information from JSON event records.

Step 1 – Understand VARIANT

Explore the event JSON structure.

Identify:

Event ID.
Event timestamp.
Event type.
Session ID.
Customer ID.
Device information.
Product items.
Step 2 – Navigate JSON fields

Use Snowflake colon and dot notation.

Convert values to appropriate SQL data types.

Step 3 – Flatten arrays

Use LATERAL FLATTEN to transform nested product items into individual rows.

Step 4 – Create CLEAN.EVENTS

Extract the event attributes into typed columns.

Step 5 – Create CLEAN.EVENT_ITEMS

Flatten the items array and extract:

Event ID.
Event type.
Product ID.
Quantity.
Step 6 – Handle malformed values

Use TRY_TO_NUMBER when quantities may contain invalid values.

Step 7 – Analyze events

Calculate:

Sessions by device.
Events per session.
Purchase sessions.
Conversion percentage.
Validation

Check the number of invalid quantities:

sql
SELECT COUNT_IF(qty IS NULL)
FROM NAMASTEMART.CLEAN.EVENT_ITEMS;

6. Chapter 05 – CLEAN Layer

Objective: Transform raw data into standardized business datasets.

Step 1 – Identify duplicates

Use COUNT and COUNT DISTINCT to inspect duplicate business keys.

Step 2 – Deduplicate orders

Use ROW_NUMBER and QUALIFY.

Keep the most recent record based on UPDATED_AT.

Step 3 – Transform order items

Calculate the discounted line amount:

sql
ROUND(
    quantity * unit_price *
    (1 - discount_pct / 100),
    2
) AS line_amount

Step 4 – Enrich customers

Create:

Full name.
Lowercase email.
Email domain.
Step 5 – Deduplicate products

Keep the latest version of each product.

Step 6 – Reconcile the layers

Compare RAW and CLEAN row counts.

Expected result

The CLEAN schema should contain:

text
CLEAN
    |
    |-- CUSTOMERS
    |-- PRODUCTS
    |-- ORDERS
    |-- ORDER_ITEMS
    |-- EVENTS
    |-- EVENT_ITEMS

7. Chapter 06 – MARTS Layer and Star Schema

Objective: Build an analytical data model.

Step 1 – Create DIM_DATE

Generate a calendar dimension.

Include:

Date key.
Full date.
Year.
Quarter.
Month.
Month name.
Day name.
Weekend indicator.
Step 2 – Create DIM_PRODUCT

Load product attributes from CLEAN.PRODUCTS.

Step 3 – Create FACT_SALES

Define the grain:

One row per order item.

Include:

Order item ID.
Order ID.
Date key.
Customer ID.
Product ID.
Order timestamp.
Order status.
Payment method.
Quantity.
Unit price.
Discount percentage.
Line amount.
Step 4 – Validate the fact table

Check:

Number of fact rows.
Number of distinct orders.
Total revenue.
Step 5 – Run analytical queries

Analyze revenue by product category and weekday.

Expected result
text
                 FACT_SALES
                /    |     \
               /     |      \
       DIM_DATE  DIM_PRODUCT  CUSTOMER_ID


Customer history will be connected through DIM_CUSTOMER in the next chapter.

8. Chapter 07 – SCD Type 2

Objective: Maintain historical customer information.

Step 1 – Create DIM_CUSTOMER

Create the customer dimension with:

Surrogate key.
Customer ID.
Full name.
Email.
City.
State.
Hash difference.
Valid from.
Valid to.
Current indicator.
Step 2 – Create STG_CUSTOMER

Create a staging view containing the attributes to track.

Calculate HASH using:

Full name.
Email.
City.
State.
Step 3 – Implement SCD Type 2

Use MERGE to:

Detect changed customers.
Expire the previous version.
Insert a new current version.
Step 4 – Simulate a customer change

Modify a customer's city and state in CLEAN.CUSTOMERS.

Step 5 – Re-run the MERGE

Verify that:

The old record becomes historical.
The new record becomes current.
Both records have correct validity periods.
Step 6 – Test idempotency

Run the MERGE again without additional changes.

No additional customer version should be created.

Step 7 – Perform a point-in-time join

Connect orders to the customer version valid when the order was placed.

9. Chapter 08 – Incremental Processing with Streams

Objective: Process only newly inserted source records.

Step 1 – Create Streams

Create append-only streams on:

RAW.ORDERS.
RAW.ORDER_ITEMS.
RAW.CUSTOMERS.
RAW.PRODUCTS.
RAW.EVENTS.
Step 2 – Upload the second batch

Upload Day 2 source files into LANDING.

Step 3 – Load new data

Re-run COPY INTO.

Snowflake tracks previously loaded files, allowing new files to be processed without intentionally reloading the same files.

Step 4 – Inspect stream changes

Use:

SYSTEM$STREAM_HAS_DATA.
COUNT.
METADATA$ACTION.
METADATA$ISUPDATE.
Step 5 – Process ORDERS

Use MERGE to insert new orders and update newer order versions.

Step 6 – Process CUSTOMERS and PRODUCTS

Use MERGE to synchronize master data.

Step 7 – Process ORDER_ITEMS and EVENTS

Insert new records into the CLEAN layer.

Important: implement a stable deduplication key or a suitable MERGE strategy for these append operations before using the pipeline repeatedly in production.

Step 8 – Synchronize MARTS

Update:

DIM_CUSTOMER using SCD Type 2.
DIM_PRODUCT using SCD Type 1.
FACT_SALES using the updated CLEAN tables.
Validation

Check the number of orders by status and compare the fact table with the CLEAN layer.

10. Chapter 09 – Pipeline Automation with Task DAG

Objective: Automate the end-to-end data pipeline.

Step 1 – Create the root task

Create T_LOAD_RAW.

Schedule it every morning at 6 AM India time.

It loads the available CSV and JSON files.

Step 2 – Create parallel cleaning tasks

Create:

T_CLEAN_SALES.
T_CLEAN_MASTER.

Both depend on T_LOAD_RAW.

Step 3 – Create the dimension task

Create T_DIMENSIONS.

It depends on T_CLEAN_MASTER.

Step 4 – Create the final fact task

Create T_FACT_SALES.

It depends on both:

T_CLEAN_SALES.
T_DIMENSIONS.
Pipeline dependency
text
                 T_LOAD_RAW
                      |
             +--------+--------+
             |                 |
        T_CLEAN_SALES     T_CLEAN_MASTER
             |                 |
             |             T_DIMENSIONS
             |                 |
             +--------+--------+
                      |
                 T_FACT_SALES

Step 5 – Enable the task graph

Tasks are created suspended.

Enable the graph through the root task.

Step 6 – Test execution

Use EXECUTE TASK to trigger the root task manually.

Step 7 – Monitor execution

Inspect task history and execution durations.

Step 8 – Pause scheduling

Suspend the root task when the demonstration is complete.

11. Chapter 10 – Dynamic Tables

Objective: Create automatically refreshed analytical datasets.

Step 1 – Create DT_DAILY_CATEGORY_SALES

Aggregate sales by:

Order date.
Product category.
Order lines.
Units.
Revenue.
Step 2 – Configure TARGET_LAG

Set a one-hour target lag.

Step 3 – Create DT_EVENT_ITEMS

Extract and flatten JSON items directly into a Dynamic Table.

Step 4 – Inspect Dynamic Tables

Use SHOW DYNAMIC TABLES.

Inspect:

Refresh mode.
Scheduling state.
Target lag.
Row counts.
Step 5 – Test incremental refresh

Recreate the sales Dynamic Table with REFRESH_MODE = INCREMENTAL.

Check that the query is supported by Snowflake's incremental refresh engine.

Step 6 – Simulate a late cancellation

Identify a placed order and update its status to CANCELLED.

Step 7 – Refresh the Dynamic Table

Trigger a manual refresh and verify that the cancelled order is no longer included in the revenue calculation.

Step 8 – Inspect refresh history

Use DYNAMIC_TABLE_REFRESH_HISTORY.

Step 9 – Suspend unused Dynamic Tables

Suspend them to avoid unnecessary refresh compute.

12. Chapter 11 – Data Quality and Security

Objective: Validate business data and protect sensitive customer information.

Step 1 – Create DQ_CHECKS

Create a view that measures failed records.

Include:

Orders without customers.
Orders without items.
Items without orders.
Items without products.
Duplicate order IDs.
Zero or negative line amounts.
Future orders.
Invalid email addresses.
Multiple current customer versions.
Fact status inconsistencies.
Step 2 – Inspect failures

Run the DQ_CHECKS view.

Filter checks where FAILED_ROWS is greater than zero.

Step 3 – Correct inconsistencies

Rebuild or synchronize the affected fact table.

Re-run the checks.

Step 4 – Create ANALYST_ROLE

Create a dedicated analyst role.

Grant only the required warehouse, database, schema and read permissions.

Step 5 – Configure masking permissions

Grant the appropriate masking policy privileges to the pipeline role.

Step 6 – Create EMAIL_MASK

Allow data engineers and authorized administrators to see the original email.

Mask the local part of the email for other roles.

Step 7 – Test access

Run the same customer query using:

DE_ROLE.
ANALYST_ROLE.

Compare the displayed email values.

Expected result

The analyst can access the customer dimension without seeing unmasked email addresses.

13. Chapter 12 – Business Analytics

Objective: Transform the analytical warehouse into useful business information.

Run the final SQL queries and interpret the results.

Analysis 1 – Daily Revenue

Calculate:

Daily orders.
Daily revenue.
Average Order Value.
Percentage change from the previous day.
Analysis 2 – Revenue by Category

Identify which product categories contribute the most revenue.

Calculate each category's percentage of total revenue.

Analysis 3 – Top Customers

Identify the five highest-revenue customers.

Include their current city.

Analysis 4 – Payment Methods

Compare:

Number of orders.
Cancellation rate.
Payment method distribution.
Analysis 5 – Website Conversion

Calculate:

Unique sessions.
Purchase sessions.
Conversion rate.
Analysis 6 – Repeat Customers

Identify customers who purchased on more than one distinct day.

Calculate the repeat customer percentage.

Final result

The MARTS layer now supports business-oriented analysis using a consistent dimensional model.

14. Final Project Validation

Before declaring the project complete, run the following checklist.

Infrastructure
Snowflake warehouse created.
Resource Monitor configured.
Pipeline role created.
Database and schemas created.
Ingestion
CSV files uploaded.
JSON files uploaded.
RAW tables populated.
Loading history inspected.
Transformation
JSON data extracted.
Duplicate records handled.
CLEAN tables populated.
Fact and dimension tables created.
Advanced Engineering
SCD Type 2 tested.
Streams created.
Incremental processing validated.
Task DAG enabled and tested.
Dynamic Tables refreshed successfully.
Quality and Security
DQ_CHECKS executed.
Data inconsistencies investigated.
Analyst role created.
Email masking tested.
Business Analytics
Daily revenue calculated.
Category revenue analyzed.
Top customers identified.
Conversion rate calculated.
Repeat customer rate calculated.
GitHub
SQL scripts organized.
README published.
Project guide published.
Screenshots added.
Sensitive credentials excluded.
15. Important Implementation Notes

This project contains learning exercises and alternative implementations.

Before treating it as production-ready, review the following:

Make incremental order-item and event loads idempotent.
Use deterministic deduplication criteria.
Validate SCD Type 2 handling for multiple changes to the same customer.
Ensure task dependencies and stream consumption are correct.
Verify Dynamic Table incremental refresh compatibility.
Ensure analysts have access to the intended objects, including future objects where necessary.
Test data masking under the actual role hierarchy.
Add automated tests and documentation if implementing dbt.

Do not run the scripts blindly in a production account. Some statements replace tables, views or policies and some simulate business updates.

16. Project Completion

At the end of this project, you will have built a Snowflake-based analytical data platform that covers the complete data engineering lifecycle:

Source Data → Ingestion → Transformation → Modeling → Incremental Processing → Orchestration → Governance → Business Analytics

The project demonstrates the ability to design, implement, validate and document a modern data warehouse pipeline.
