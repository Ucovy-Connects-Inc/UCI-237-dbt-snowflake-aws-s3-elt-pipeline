# UCI-237 — Modern ELT Analytics Pipeline

End-to-end analytics engineering project using **AWS S3**, **Snowflake**, and **dbt**. It loads raw CSV files from S3 into Snowflake, creates typed staging views, SCD Type 2 customer history, dimensions, an incremental order fact table, automated data-quality tests, and dbt documentation/lineage.

## Architecture

```text
CSV files
   |
   v
AWS S3 (uci237/raw)
   |
   v
Snowflake external stage + COPY INTO
   |
   v
UCI237_DB.RAW
   |
   v
dbt staging views
   |
   +--> customers_snapshot (SCD2) --> dim_customers
   +--> stg_products -------------> dim_products
   +--> stg_orders + dimensions ---> fct_orders (incremental merge)
                                      |
                                      v
                               analytics reporting
```

## Repository structure

```text
aws/                  IAM policy and trust-policy templates
sample_data/          Small customer, product, and order CSV files
snowflake/             Snowflake setup, integration, load, and validation SQL
models/staging/        dbt sources and staging models
models/marts/          dimension and fact models plus tests/descriptions
snapshots/             customer SCD Type 2 snapshot
tests/                 singular business-rule tests
scripts/               Windows PowerShell setup/run helpers
docs/                  acceptance checklist, SCD2 validation, PR description
```

## Fast execution steps

### 1. Upload the sample data to S3

From the repository root in PowerShell:

```powershell
.\scripts\upload_to_s3.ps1 -BucketName <globally-unique-bucket-name> -Region us-east-1
```

This creates/uploads:

```text
s3://<bucket>/uci237/raw/customers/customers.csv
s3://<bucket>/uci237/raw/products/products.csv
s3://<bucket>/uci237/raw/orders/orders.csv
```

### 2. Configure Snowflake access to S3

1. Run `snowflake/01_create_base_objects.sql` in Snowsight.
2. Create an AWS IAM role using `aws/s3-read-policy.template.json`.
3. Edit and run `snowflake/02_create_storage_integration.sql`.
4. Run `DESC INTEGRATION UCI237_S3_INT` and copy the returned IAM user ARN and external ID into `aws/snowflake-trust-policy.template.json`.
5. Update the AWS IAM role trust policy with those values.
6. Edit the bucket placeholder and run `snowflake/03_create_stage_and_load.sql`.
7. Confirm the raw counts are 5 customers, 5 products, and 8 orders.

Never commit AWS keys or Snowflake passwords.

### 3. Configure dbt

```powershell
Copy-Item scripts\set_dbt_env.ps1.example scripts\set_dbt_env.ps1
```

Fill the Snowflake values in `scripts/set_dbt_env.ps1`, then run:

```powershell
. .\scripts\set_dbt_env.ps1
.\scripts\run_dbt.ps1
```

The script executes:

```text
dbt debug
dbt run --select tag:staging
dbt snapshot
dbt run --select tag:dimension tag:fact
dbt test
dbt docs generate
dbt ls
```

Open the lineage graph:

```powershell
dbt docs serve
```

### 4. Validate incremental processing

Run the fact model twice:

```powershell
dbt run --select fct_orders --full-refresh
dbt run --select fct_orders
```

The model is configured with `materialized='incremental'`, `unique_key='order_id'`, and Snowflake `merge`. The second run processes only records at or after the most recent target update window and does not create duplicate order IDs.

### 5. Validate SCD Type 2

Follow `docs/SCD2_VALIDATION.md`. Update customer `1001` with a newer `UPDATED_AT`, rerun staging and snapshot, and confirm the prior version is closed with `DBT_VALID_TO` while the newest version remains current.

### 6. Final evidence

Use `docs/ACCEPTANCE_CHECKLIST.md` and run `snowflake/04_validate_acceptance.sql`. Save screenshots of the successful Snowflake load, dbt run/test output, SCD2 history, and dbt lineage before marking Jira complete.

## Useful commands

```powershell
python scripts/static_validate.py
dbt debug
dbt source freshness
dbt run
dbt snapshot
dbt test
dbt docs generate
dbt docs serve
dbt clean
```

## Security

Credentials are read from environment variables through `profiles.yml.example`. Local environment scripts, `profiles.yml`, `.env`, compiled artifacts, and logs are excluded by `.gitignore`.
