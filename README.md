# End-to-End Project: dbt x Snowflake

## Overview
This project implements a modern ELT pipeline, from raw data to analytics-ready tables. It follows analytics engineering best practices: modularity, testing, documentation, and version control.

## Goals
- Load raw data into Snowflake
- Transform data with dbt (staging, intermediate, marts)
- Ensure data quality with dbt tests
- Document models and lineage
- Automate runs with a CI/CD pipeline

## Tech Stack
- **Data warehouse**: Snowflake
- **Transformation**: dbt (dbt-snowflake)
- **Languages**: SQL, Jinja, YAML
- **Version control**: Git / GitHub
- **Orchestration / CI**: GitHub Actions (or dbt Cloud)
- **Visualization** (optional): Power BI / Tableau / Metabase

## Architecture
Sources (CSV / API / S3)
→ Snowflake (RAW schema)
→ dbt staging (cleaning, renaming, typing)
→ dbt intermediate (business logic, joins)
→ dbt marts (facts and dimensions)
→ BI / Reporting

## Repository Structure
├── models/
│   ├── staging/
│   ├── intermediate/
│   └── marts/
├── seeds/
├── snapshots/
├── macros/
├── tests/
├── dbt_project.yml
├── profiles.yml.example
└── README.md

## Key Features
- Incremental dbt models
- Generic and custom tests (unique, not_null, relationships)
- Snapshots (SCD Type 2)
- Reusable macros
- Auto-generated documentation (`dbt docs generate`)
- Source freshness checks

## Getting Started
1. Clone the repo: `git clone <repo-url>`
2. Install dbt: `pip install dbt-snowflake`
3. Configure `~/.dbt/profiles.yml` (see `profiles.yml.example`)
4. Test the connection: `dbt debug`
5. Run the project: `dbt deps && dbt build`
6. Generate docs: `dbt docs generate && dbt docs serve`

## Results
Reliable, tested, and documented analytics tables ready for analysis and reporting.

## Author
Abdeldjalil Benaifa
