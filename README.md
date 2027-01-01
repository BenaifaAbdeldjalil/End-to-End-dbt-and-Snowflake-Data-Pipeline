<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>NamasteMart | Data Engineering Project</title>

    <style>
        :root {
            --primary: #29b5e8;
            --dark: #17212b;
            --background: #f5f8fb;
            --text: #334155;
            --border: #dce5ed;
            --accent: #16a085;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background: var(--background);
            color: var(--text);
            line-height: 1.7;
        }

        header {
            background: linear-gradient(135deg, #17212b, #174c65);
            color: white;
            padding: 65px 20px;
            text-align: center;
        }

        header h1 {
            font-size: 42px;
            margin-bottom: 15px;
        }

        header p {
            max-width: 760px;
            margin: auto;
            color: #dceaf2;
        }

        .badges {
            margin-top: 25px;
        }

        .badges span {
            display: inline-block;
            background: #ffffff18;
            border: 1px solid #ffffff50;
            padding: 6px 12px;
            border-radius: 20px;
            margin: 5px;
            font-size: 12px;
        }

        main {
            max-width: 1100px;
            margin: 35px auto;
            padding: 0 20px;
        }

        section {
            background: white;
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 28px;
            margin-bottom: 25px;
        }

        h2 {
            color: var(--dark);
            border-bottom: 2px solid var(--primary);
            padding-bottom: 10px;
            margin-bottom: 20px;
        }

        h3 {
            color: #176b8c;
            margin: 18px 0 8px;
        }

        p {
            margin-bottom: 12px;
        }

        ul, ol {
            padding-left: 25px;
            margin: 12px 0;
        }

        li {
            margin-bottom: 7px;
        }

        a {
            color: #087da9;
            text-decoration: none;
        }

        a:hover {
            text-decoration: underline;
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 15px;
        }

        .card {
            background: #f5f9fc;
            border: 1px solid var(--border);
            border-radius: 9px;
            padding: 18px;
        }

        .card h3 {
            margin-top: 0;
        }

        .bronze {
            border-left: 5px solid #cd8b45;
        }

        .silver {
            border-left: 5px solid #94a3b8;
        }

        .gold {
            border-left: 5px solid #e4b83f;
        }

        .architecture {
            background: #17212b;
            color: white;
            padding: 25px;
            border-radius: 10px;
            text-align: center;
            overflow-x: auto;
        }

        .architecture .node {
            background: #25465b;
            border: 1px solid #4d849d;
            padding: 12px;
            border-radius: 7px;
            margin: 8px auto;
            max-width: 350px;
        }

        .architecture .arrow {
            color: #29b5e8;
            font-size: 22px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }

        th, td {
            border: 1px solid var(--border);
            padding: 11px;
            text-align: left;
        }

        th {
            background: #eaf5fa;
            color: var(--dark);
        }

        code {
            background: #edf3f7;
            padding: 3px 6px;
            border-radius: 4px;
            font-size: 13px;
        }

        .note {
            background: #eaf7fc;
            border-left: 4px solid var(--primary);
            padding: 15px;
            margin-top: 15px;
        }

        footer {
            background: var(--dark);
            color: white;
            text-align: center;
            padding: 30px 15px;
        }

        @media (max-width: 600px) {
            header h1 {
                font-size: 30px;
            }

            section {
                padding: 20px;
            }
        }
    </style>
</head>

<body>

<header>
    <h1>NamasteMart</h1>

    <p>
        End-to-End Data Engineering Project
        using Snowflake SQL and Modern Data
        Warehouse Architecture.
    </p>

    <div class="badges">
        <span>Snowflake</span>
        <span>SQL</span>
        <span>Data Engineering</span>
        <span>Medallion Architecture</span>
        <span>ETL / ELT</span>
        <span>Data Analytics</span>
    </div>
</header>

<main>

    <section>
        <h2>01. Project Overview</h2>

        <p>
            NamasteMart is a practical end-to-end Data Engineering
            project designed to demonstrate the development of a
            modern cloud data platform using Snowflake.
        </p>

        <p>
            The project processes structured and semi-structured
            data from CSV and JSON files, transforms raw datasets
            into analytical models, automates data pipelines and
            delivers business-ready information.
        </p>

        <p>
            It covers the complete data lifecycle, from ingestion
            and transformation to orchestration, governance and
            business intelligence.
        </p>
    </section>

    <section>
        <h2>02. Project Objectives</h2>

        <ul>
            <li>Build a cloud data warehouse with Snowflake.</li>
            <li>Implement a Bronze, Silver and Gold architecture.</li>
            <li>Ingest CSV and JSON source files.</li>
            <li>Transform and clean operational datasets.</li>
            <li>Implement dimensional data modeling.</li>
            <li>Track historical customer changes with SCD Type 2.</li>
            <li>Process incremental data with Snowflake Streams.</li>
            <li>Automate workflows using Snowflake Tasks.</li>
            <li>Build automatically refreshed Dynamic Tables.</li>
            <li>Implement data quality and security controls.</li>
            <li>Deliver business analytics and KPIs.</li>
        </ul>
    </section>

    <section>
        <h2>03. Technology Stack</h2>

        <div class="grid">

            <div class="card">
                <h3>Snowflake</h3>
                <p>Cloud data warehouse and compute infrastructure.</p>
            </div>

            <div class="card">
                <h3>SQL</h3>
                <p>Data ingestion, transformation and analytics.</p>
            </div>

            <div class="card">
                <h3>Streams</h3>
                <p>Incremental data capture and processing.</p>
            </div>

            <div class="card">
                <h3>Tasks</h3>
                <p>Pipeline scheduling and DAG orchestration.</p>
            </div>

            <div class="card">
                <h3>Dynamic Tables</h3>
                <p>Automatically refreshed analytical datasets.</p>
            </div>

            <div class="card">
                <h3>Data Modeling</h3>
                <p>Star Schema, dimensions and fact tables.</p>
            </div>

            <div class="card">
                <h3>Data Governance</h3>
                <p>RBAC, masking policies and quality checks.</p>
            </div>

            <div class="card">
                <h3>dbt Concepts</h3>
                <p>Layered transformations and analytical modeling.</p>
            </div>

        </div>

        <div class="note">
            <strong>Implementation note:</strong>
            This repository currently implements the main pipeline
            with Snowflake SQL. dbt is represented through its
            transformation and modeling principles, not yet through
            a complete executable dbt project.
        </div>
    </section>

    <section>
        <h2>04. Data Architecture</h2>

        <div class="architecture">

            <div class="node">SOURCE SYSTEMS</div>
            <div class="arrow">↓</div>

            <div class="node">CSV / JSON FILES</div>
            <div class="arrow">↓</div>

            <div class="node">SNOWFLAKE INTERNAL STAGE</div>
            <div class="arrow">↓</div>

            <div class="node">BRONZE - RAW LAYER</div>
            <div class="arrow">↓</div>

            <div class="node">SILVER - CLEAN LAYER</div>
            <div class="arrow">↓</div>

            <div class="node">GOLD - MARTS LAYER</div>
            <div class="arrow">↓</div>

            <div class="node">DIMENSIONS + FACT TABLES</div>
            <div class="arrow">↓</div>

            <div class="node">DATA QUALITY & SECURITY</div>
            <div class="arrow">↓</div>

            <div class="node">BUSINESS ANALYTICS</div>

        </div>
    </section>

    <section>
        <h2>05. Medallion Architecture</h2>

        <div class="grid">

            <div class="card bronze">
                <h3>Bronze - RAW</h3>
                <ul>
                    <li>Source file ingestion</li>
                    <li>CSV and JSON loading</li>
                    <li>Internal stages</li>
                    <li>COPY INTO</li>
                    <li>Load monitoring</li>
                </ul>
            </div>

            <div class="card silver">
                <h3>Silver - CLEAN</h3>
                <ul>
                    <li>Data cleaning</li>
                    <li>Deduplication</li>
                    <li>Data type conversion</li>
                    <li>Business transformations</li>
                    <li>Incremental processing</li>
                </ul>
            </div>

            <div class="card gold">
                <h3>Gold - MARTS</h3>
                <ul>
                    <li>Star Schema</li>
                    <li>Fact tables</li>
                    <li>Dimension tables</li>
                    <li>SCD Type 2</li>
                    <li>Business KPIs</li>
                </ul>
            </div>

        </div>
    </section>

    <section>
        <h2>06. Project Chapters</h2>

        <table>
            <thead>
                <tr>
                    <th>Chapter</th>
                    <th>Topic</th>
                    <th>Main Concepts</th>
                </tr>
            </thead>

            <tbody>
                <tr>
                    <td>01</td>
                    <td>Environment Setup</td>
                    <td>Roles, Warehouse, Resource Monitor</td>
                </tr>
                <tr>
                    <td>02</td>
                    <td>Stages & File Formats</td>
                    <td>CSV, JSON, Internal Stages</td>
                </tr>
                <tr>
                    <td>03</td>
                    <td>RAW Ingestion</td>
                    <td>COPY INTO, Validation</td>
                </tr>
                <tr>
                    <td>04</td>
                    <td>Semi-Structured Data</td>
                    <td>VARIANT, FLATTEN</td>
                </tr>
                <tr>
                    <td>05</td>
                    <td>CLEAN Layer</td>
                    <td>Deduplication, Transformation</td>
                </tr>
                <tr>
                    <td>06</td>
                    <td>Star Schema</td>
                    <td>Dimensions, Fact Tables</td>
                </tr>
                <tr>
                    <td>07</td>
                    <td>SCD Type 2</td>
                    <td>Historical Tracking, MERGE</td>
                </tr>
                <tr>
                    <td>08</td>
                    <td>Incremental Streams</td>
                    <td>Streams, Incremental Loads</td>
                </tr>
                <tr>
                    <td>09</td>
                    <td>Task DAG</td>
                    <td>Orchestration, Dependencies</td>
                </tr>
                <tr>
                    <td>10</td>
                    <td>Dynamic Tables</td>
                    <td>Target Lag, Refresh</td>
                </tr>
                <tr>
                    <td>11</td>
                    <td>Data Quality & Security</td>
                    <td>DQ, RBAC, Masking</td>
                </tr>
                <tr>
                    <td>12</td>
                    <td>Business Analytics</td>
                    <td>Revenue, Conversion, Retention</td>
                </tr>
            </tbody>
        </table>
    </section>

    <section>
        <h2>07. Business Analytics</h2>

        <p>
            The Gold layer provides analytical datasets for
            business reporting and decision-making.
        </p>

        <ul>
            <li>Daily revenue and revenue growth.</li>
            <li>Average Order Value (AOV).</li>
            <li>Revenue by product category.</li>
            <li>Top five customers by revenue.</li>
            <li>Payment method distribution.</li>
            <li>Order cancellation rate.</li>
            <li>Website conversion rate.</li>
            <li>Repeat customer rate.</li>
        </ul>
    </section>

    <section>
        <h2>08. How to Run the Project</h2>

        <ol>
            <li>Create a Snowflake account.</li>
            <li>Configure the environment and permissions.</li>
            <li>Execute SQL scripts in numerical order.</li>
            <li>Upload the source CSV and JSON files.</li>
            <li>Load data into the RAW layer.</li>
            <li>Build the CLEAN transformation layer.</li>
            <li>Create the MARTS dimensional model.</li>
            <li>Configure incremental processing and automation.</li>
            <li>Run data quality and security checks.</li>
            <li>Execute business analytics queries.</li>
        </ol>

        <p>
            See <a href="PROJECT_GUIDE.md">PROJECT_GUIDE.md</a>
            for the detailed implementation instructions.
        </p>
    </section>

    <section>
        <h2>09. Skills Demonstrated</h2>

        <ul>
            <li>Cloud Data Engineering</li>
            <li>Snowflake SQL Development</li>
            <li>ETL / ELT Pipeline Design</li>
            <li>Medallion Architecture</li>
            <li>Dimensional Data Modeling</li>
            <li>Incremental Data Processing</li>
            <li>Pipeline Orchestration</li>
            <li>Data Quality and Governance</li>
            <li>Data Security</li>
            <li>Business Analytics</li>
        </ul>
    </section>

    <section>
        <h2>10. Repository</h2>

        <p>
            Explore the SQL scripts, documentation and implementation
            steps in this repository.
        </p>

        <p>
            <a href="./sql/">Browse SQL Scripts</a>
            |
            <a href="./PROJECT_GUIDE.md">Implementation Guide</a>
        </p>
    </section>

    <section>
        <h2>11. Author & License</h2>

        <p>
            <strong>Project:</strong> NamasteMart Data Engineering
        </p>

        <p>
            <strong>Focus:</strong> End-to-End Data Engineering
            with Snowflake.
        </p>

        <p>
            Educational and portfolio project.
            See LICENSE for usage terms.
        </p>
    </section>

</main>

<footer>
    <p>NamasteMart - End-to-End Data Engineering Project</p>
    <p>Built with Snowflake SQL</p>
</footer>

</body>
</html>
