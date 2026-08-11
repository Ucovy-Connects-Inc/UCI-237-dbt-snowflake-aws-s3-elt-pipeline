## UCI-237: Modern ELT Pipeline using AWS S3, Snowflake, and dbt

### Summary
- Added secure AWS S3 to Snowflake ingestion scripts using a storage integration, external stage, and `COPY INTO`.
- Added dbt source definitions and typed staging models for customers, products, and orders.
- Added customer and product dimensions and an incremental order fact model using Snowflake `merge`.
- Added an SCD Type 2 customer snapshot using the timestamp strategy.
- Added generic and singular data-quality tests.
- Added dbt documentation, exposure, lineage, sample data, runbook, and validation checklist.

### Validation performed
- [ ] Snowflake raw load completed with non-zero row counts.
- [ ] `dbt debug` passed.
- [ ] `dbt run` passed.
- [ ] `dbt snapshot` passed and SCD2 change was validated.
- [ ] `dbt test` passed.
- [ ] `dbt docs generate` passed and lineage was reviewed.

### Jira
UCI-237
