NamasteMart – End-to-End Data Engineering Project

!Snowflake !SQL !Data Engineering !Architecture !Status

Project Overview

NamasteMart is an end-to-end Data Engineering project built around Snowflake, SQL and modern data warehousing concepts.

The project demonstrates how to design, implement and automate a complete data pipeline, starting from raw source files and ending with business-ready analytical datasets.

It covers the main stages of a modern data platform:

Data ingestion from CSV and JSON files.
Data transformation using SQL.
Medallion architecture (Bronze, Silver and Gold).
Dimensional data modeling and Star Schema.
Slowly Changing Dimensions (SCD Type 2).
Incremental data processing using Snowflake Streams.
Pipeline orchestration using Snowflake Tasks and Task DAGs.
Automated transformations using Dynamic Tables.
Data quality monitoring and data governance.
Role-Based Access Control (RBAC) and Dynamic Data Masking.
Business analytics and KPI reporting.

The project is organized into 12 progressive chapters, covering both technical implementation and business-oriented analytics.

Project Objectives

The main objectives are to:

Build a cloud-based data warehouse using Snowflake.
Implement a structured and scalable ETL/ELT architecture.
Process structured and semi-structured data.
Maintain reliable and consistent analytical datasets.
Automate data processing and pipeline execution.
Implement data quality and security controls.
Deliver meaningful business insights through SQL analytics.
Technology Stack
Technology	Purpose
Snowflake	Cloud Data Warehouse
SQL	Data ingestion and transformation
Snowflake Streams	Incremental data processing
Snowflake Tasks	Pipeline orchestration
Dynamic Tables	Automated data refresh
VARIANT / FLATTEN	Semi-structured JSON processing
MERGE	Incremental updates and upserts
SCD Type 2	Historical data tracking
RBAC	Access management
Dynamic Data Masking	Sensitive data protection
dbt concepts	Staging, intermediate and mart modeling

Note: The current implementation primarily uses Snowflake SQL. The architecture and transformation layers are designed around dbt principles. A complete dbt deployment can be added with dbt models, dbt_project.yml, sources, tests and Snowflake adapter configuration.

Architecture – Medallion Data Model

The project follows the Medallion Architecture, separating data into three logical layers.

Bronze Layer – RAW

The RAW layer stores source data as it arrives from operational systems.

Main operations:

CSV and JSON ingestion.
Snowflake internal stages.
File format configuration.
COPY INTO commands.
Source data validation.
File-level ingestion monitoring.
Silver Layer – CLEAN

The CLEAN layer contains standardized and transformed datasets.

Main operations:

Data type normalization.
Duplicate removal.
Latest-record selection.
Business rule transformations.
JSON extraction and flattening.
Incremental data processing.
Gold Layer – MARTS

The MARTS layer contains business-ready analytical datasets.

Main operations:

Dimension tables.
Fact tables.
Star Schema modeling.
SCD Type 2 customer history.
Analytical aggregations.
Business KPI calculations.
Project Structure
text
NamasteMart-Data-Engineering/
│
├── README.md
├── LICENSE
├── .gitignore
│
├── 01-environment-setup/
│   ├── 01_environment_setup.sql
│   └── README.md
│
├── 02-stages-file-formats/
│   ├── 02_stages_and_file_formats.sql
│   └── README.md
│
├── 03-raw-data-ingestion/
│   ├── 03_raw_data_ingestion.sql
│   └── README.md
│
├── 04-semi-structured-data/
│   ├── 04_semi_structured_data.sql
│   └── README.md
│
├── 05-clean-layer/
│   ├── 05_clean_layer.sql
│   └── README.md
│
├── 06-star-schema/
│   ├── 06_star_schema.sql
│   └── README.md
│
├── 07-scd-type-2/
│   ├── 07_scd_type_2.sql
│   └── README.md
│
├── 08-incremental-streams/
│   ├── 08_incremental_streams.sql
│   └── README.md
│
├── 09-task-dag/
│   ├── 09_automate_pipeline_task_dag.sql
│   └── README.md
│
├── 10-dynamic-tables/
│   ├── 10_snowflake_dynamic_tables.sql
│   └── README.md
│
├── 11-data-quality-security/
│   ├── 11_data_quality_and_data_masking.sql
│   └── README.md
│
└── 12-business-analytics/
    ├── 12_business_analytics_and_reporting.sql
    └── README.md

Chapter Breakdown
Chapter 01 – Environment Setup

Create the Snowflake environment and configure the infrastructure required by the pipeline.

Topics:

Snowflake roles and permissions.
Virtual warehouse configuration.
Resource monitors and cost management.
Database and schema creation.
Medallion architecture initialization.
Chapter 02 – Stages & File Formats

Configure data landing zones and source file formats.

Topics:

Internal stages.
CSV and JSON file formats.
File inventory.
Staged file inspection.
Source data profiling.
File metadata and lineage.
Chapter 03 – RAW Data Ingestion

Load source datasets into Snowflake using COPY INTO.

Topics:

RAW table creation.
CSV and JSON ingestion.
COPY INTO.
Error handling.
Load validation.
COPY_HISTORY.
Data reconciliation.
Chapter 04 – Semi-Structured Data

Process JSON event data using Snowflake semi-structured data capabilities.

Topics:

VARIANT data types.
JSON path navigation.
Type casting.
LATERAL FLATTEN.
TRY_TO_NUMBER.
Event and session analytics.
Chapter 05 – CLEAN Layer

Build standardized datasets from raw source tables.

Topics:

Data cleaning.
Deduplication.
ROW_NUMBER.
QUALIFY.
Data enrichment.
Calculated business attributes.
RAW versus CLEAN reconciliation.
Chapter 06 – Star Schema

Design the analytical data warehouse using dimensional modeling.

Topics:

DIM_DATE.
DIM_PRODUCT.
FACT_SALES.
Fact table grain.
Dimension modeling.
Analytical SQL queries.
Chapter 07 – SCD Type 2

Implement historical customer tracking.

Topics:

Slowly Changing Dimensions Type 2.
MERGE statements.
Hash-based change detection.
Validity periods.
Current and historical records.
Point-in-time joins.
Idempotent processing.
Chapter 08 – Incremental Loads with Streams

Process newly arriving records without reprocessing the entire dataset.

Topics:

Snowflake Streams.
APPEND_ONLY streams.
Stream offsets.
Incremental MERGE.
RAW to CLEAN processing.
Dimension synchronization.
Fact table reconciliation.
Chapter 09 – Task DAG Automation

Automate the pipeline using Snowflake Tasks.

Topics:

Root task configuration.
Task dependencies.
Parallel processing.
Task DAG orchestration.
Automated execution.
Task monitoring.
Scheduled pipeline management.
Chapter 10 – Dynamic Tables

Build automatically refreshed analytical datasets.

Topics:

Dynamic Tables.
Target lag.
Incremental refresh.
JSON event transformations.
Late-arriving updates.
Refresh history.
Resource management.
Chapter 11 – Data Quality & Security

Ensure data reliability and protect sensitive customer information.

Topics:

Centralized data quality checks.
Referential integrity.
Duplicate detection.
Business rule validation.
Data reconciliation.
Role-Based Access Control.
Dynamic Data Masking.
Customer email protection.
Chapter 12 – Serving the Business

Transform warehouse data into business-oriented analytical insights.

Topics:

Daily revenue analysis.
Day-over-day growth.
Average Order Value.
Revenue by product category.
Top customers.
Payment method analysis.
E-commerce conversion rate.
Repeat customer analysis.
Pipeline Workflow
text
           SOURCE SYSTEMS
                 |
                 v
          CSV / JSON FILES
                 |
                 v
          SNOWFLAKE STAGE
                 |
                 v
          BRONZE - RAW
                 |
                 v
       SILVER - CLEAN LAYER
                 |
       +---------+---------+
       |                   |
  DATA CLEANING       STREAM PROCESSING
       |                   |
       +---------+---------+
                 |
                 v
          GOLD - MARTS
                 |
       +---------+---------+
       |                   |
  DIMENSIONS           FACT SALES
       |                   |
       +---------+---------+
                 |
                 v
       TASKS / DYNAMIC TABLES
                 |
                 v
        DATA QUALITY & SECURITY
                 |
                 v
         BUSINESS ANALYTICS
                 |
                 v
       BUSINESS-READY DATA

Key Business Metrics

The final analytical layer provides several business KPIs:

Metric	Description
Total Revenue	Overall sales revenue
Daily Revenue	Revenue generated per day
Average Order Value	Average revenue per order
Revenue Growth	Daily revenue variation
Category Revenue Share	Revenue contribution by category
Top Customers	Highest-revenue customers
Cancellation Rate	Percentage of cancelled orders
Conversion Rate	Percentage of purchasing sessions
Repeat Customer Rate	Customers purchasing on multiple days
How to Run the Project
Prerequisites
Snowflake account.
ACCOUNTADMIN access for initial environment configuration.
Snowflake SQL worksheet or SnowSQL.
Source CSV and JSON datasets.
Appropriate warehouse and database permissions.
Execution Order

Run the SQL scripts in numerical order, from Chapter 01 to Chapter 12.

Configure the Snowflake environment.
Create stages and file formats.
Load source files into RAW.
Explore and transform JSON data.
Build CLEAN datasets.
Create the Star Schema.
Implement SCD Type 2.
Configure incremental processing with Streams.
Automate the pipeline with Tasks.
Create and monitor Dynamic Tables.
Implement data quality and security controls.
Execute business analytics queries.
Important

Some chapters contain demonstration queries, simulated updates and alternative implementations. Review the execution notes before running them.

The project should be executed in a controlled development environment before any production deployment.

Skills Demonstrated

This project demonstrates practical knowledge of:

Data Engineering.
Cloud Data Warehousing.
Snowflake SQL.
ETL / ELT Pipelines.
Medallion Architecture.
Dimensional Modeling.
Star Schema.
Slowly Changing Dimensions.
Incremental Data Processing.
Pipeline Orchestration.
Semi-Structured Data.
Data Quality and Governance.
Data Security.
Business Intelligence.
Author

Data Engineering Portfolio Project

NamasteMart – End-to-End Data Engineering with Snowflake.

This repository documents the development of a complete analytical data platform, from raw data ingestion to business-ready reporting.

License

This project is available for educational and portfolio purposes under the MIT License.
