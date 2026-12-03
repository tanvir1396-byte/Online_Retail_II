# Online Retail II — Data Engineering Project

## Project Overview

This project builds an ETL pipeline using Python, Google BigQuery, and dbt to process and analyze the Online Retail II dataset.

The pipeline loads CSV files into BigQuery, transforms raw data into a clean staging model, and creates analytical tables for country-level sales and monthly revenue trends.

## Tech Stack

- Python (Pandas, pandas-gbq)
- Google BigQuery
- SQL
- dbt (dbt-bigquery)

## Data Pipeline

The project follows a simple Bronze–Silver–Gold architecture:

- **Bronze:** Python loads CSV data into BigQuery and tracks successfully loaded files.
- **Silver:** dbt staging model cleans values, converts data types, and identifies cancelled invoices and returns.
- **Gold:** dbt creates analytical models for country-wise sales and monthly cumulative sales.

## Key Transformations

- Converted invoice dates from strings into TIMESTAMP values.
- Standardized column values and data types.
- Identified cancelled invoices using invoice IDs starting with `C`.
- Identified return transactions using negative quantities.
- Excluded cancelled invoices from sales aggregations.
- Used incremental MERGE in the country-level sales model.
- Used window functions to calculate cumulative monthly orders and revenue.

## MERGE (UPSERT) Practice

Two approaches were implemented to practice BigQuery MERGE operations:

- **Manual MERGE:** A standalone SQL query (`manual_gbq_merge.sql`) updates existing country-level sales records and inserts new countries.
- **dbt Incremental MERGE:** The `country_sales` dbt model uses incremental materialization with the MERGE strategy. It aggregates the source data and updates or inserts country-level records.

The manual SQL query is kept as a separate learning exercise, while dbt manages the incremental model as part of the transformation pipeline.

## Key Findings & Data Insights

### Country-wise Sales Performance

The United Kingdom was the dominant market, generating approximately 17.71 million in revenue across 41,793 distinct invoices. EIRE ranked second with approximately 664,431.78 in revenue, followed by the Netherlands with 554,232.34. The UK's revenue was approximately 26.7 times higher than EIRE's.

### Monthly Revenue Performance

November 2011 recorded the highest monthly revenue at approximately 1.51 million, generated from 3,021 distinct invoices. November 2010 followed with approximately 1.47 million in revenue across 3,093 invoices. Across the 25 months covered by the dataset, cumulative revenue reached approximately 20.81 million.

### Data Coverage Note

The dataset covers December 2009 through December 2011. However, December 2011 is a partial month, with the latest recorded invoice dated December 9, 2011. Its sales figures should therefore not be directly compared with complete months.

### Sales Calculation Note

Cancelled invoices are excluded from sales aggregations. Return transactions with negative quantities are retained, so they can reduce total quantity and revenue.

## How to Run

1. Place the CSV files inside the `raw_data` folder.
2. Configure the BigQuery project ID and CSV folder path in `config.py`.
3. Create the required `file_load_tracking` table in the Bronze dataset before the first load:

   ```sql
   CREATE TABLE IF NOT EXISTS
   `YOUR_PROJECT_ID.Bronze_layer.file_load_tracking`
   (
       file_name STRING,
       status STRING,
       loaded_at TIMESTAMP,
       row_count INT64
   );
   ```

   Replace `YOUR_PROJECT_ID` with your actual Google Cloud project ID.

4. Install the Python dependencies:

   ```bash
   pip install -r requirements.txt
   ```

5. Run the Python ingestion script:

   ```bash
   python bronze.py
   ```

6. Configure the dbt BigQuery profile in `profiles.yml`.
7. Check the connection and run the dbt models:

   ```bash
   dbt debug
   dbt run
   dbt test
   ```

## Security

- Do not commit `profiles.yml` or service account JSON credentials to GitHub.
- Keep raw CSV files and other sensitive local files out of version control.

## Project Goal

The goal of this project is to demonstrate practical data engineering skills, including file-based incremental ingestion, data cleaning, BigQuery transformations, dbt modeling, incremental MERGE operations, and analytical SQL.