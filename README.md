#  End-to-End Data Engineering Project

#  !Snowflake !SQL !Data Engineering !Status

Overview

NamasteMart is an end-to-end Data Engineering project built with Snowflake SQL.

The objective is to design and implement a modern data warehouse pipeline, from raw data ingestion to business analytics.

The project demonstrates practical Data Engineering skills through 12 chapters covering ingestion, transformation, data modeling, incremental processing, orchestration, governance and analytics.
#  
#   Architecture
text
          SOURCE DATA
       CSV / JSON FILES
               |
               v
       SNOWFLAKE LANDING
               |
               v
       BRONZE - RAW LAYER
               |
               v
       SILVER - CLEAN LAYER
               |
               v
        GOLD - MARTS LAYER
               |
               v
       BUSINESS ANALYTICS

Technology Stack
Technology	Purpose
Snowflake	Cloud Data Warehouse
SQL	Data transformation
Snowflake Streams	Incremental data processing
Snowflake Tasks	Pipeline orchestration
Dynamic Tables	Automated data refresh
SCD Type 2	Historical data tracking
Git & GitHub	Version control
Project Chapters
Chapter	Topic
01	Environment Setup
02	Stages & File Formats
03	RAW Data Ingestion
04	Semi-Structured Data
05	CLEAN Layer
06	Star Schema & MARTS
07	SCD Type 2
08	Incremental Loads with Streams
09	Automated Pipeline with Task DAG
10	Dynamic Tables
11	Data Quality & Data Masking
12	Business Analytics
Repository Structure
text
NamasteMart/
├── README.md
├── README.html
├── PROJECT_GUIDE.md
├── sql/
└── docs/
    └── screenshots/

Key Data Engineering Concepts
Bronze, Silver and Gold architecture.
CSV and JSON ingestion using COPY INTO.
Semi-structured data processing with VARIANT and FLATTEN.
Data cleansing and deduplication.
Dimensional modeling and Star Schema.
Slowly Changing Dimensions Type 2.
Incremental ingestion with Streams.
Pipeline automation with Tasks.
Dynamic Tables and automated refresh.
Data quality monitoring.
Role-based access control.
Dynamic data masking.
Business KPI reporting.
Business Analytics

#   The final MARTS layer supports:

Daily revenue analysis.
Revenue by product category.
Top five customers.
Payment method analysis.
Website conversion rate.
Repeat customer analysis.
Getting Started
Set up a Snowflake account.
Execute the SQL scripts in chapter order.
Upload the source CSV and JSON files.
Validate the RAW and CLEAN layers.
Build the MARTS dimensional model.
Test incremental processing and orchestration.
Execute data quality checks.
Run the final business analytics queries.

#  For detailed instructions, see PROJECT_GUIDE.md.

Project Documentation
Implementation Guide
HTML Project Presentation
SQL Scripts
Author

#  Data Engineering Portfolio Project

Focus: Snowflake | SQL | Data Warehousing | ETL/ELT | Analytics

Built to demonstrate an end-to-end modern Data Engineering workflow.
