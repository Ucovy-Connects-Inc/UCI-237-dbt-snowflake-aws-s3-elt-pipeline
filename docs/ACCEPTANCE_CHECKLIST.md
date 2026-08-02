# UCI-237 Acceptance Checklist

Do not mark an item complete until you have execution evidence.

- [ ] **S3 to Snowflake ingestion:** `LIST @UCI237_S3_STAGE`, three successful `COPY INTO` results, and non-zero raw row counts.
- [ ] **dbt configured:** `dbt debug` returns `All checks passed`.
- [ ] **Staging, fact, dimensions:** `dbt run` succeeds and Snowflake shows `STG_*`, `DIM_*`, and `FCT_ORDERS` objects.
- [ ] **Incremental model:** run `dbt run --select fct_orders` twice; second execution uses incremental merge without duplicates.
- [ ] **SCD2 snapshot:** run `dbt snapshot`, update one raw customer with a newer `UPDATED_AT`, run `dbt snapshot` again, and confirm one closed plus one current version.
- [ ] **Data quality:** `dbt test` completes with PASS and no errors.
- [ ] **Documentation/lineage:** `dbt docs generate` succeeds; open with `dbt docs serve` and capture the lineage graph.

## Evidence to attach to Jira or PR

1. Snowflake raw row counts and COPY history screenshot.
2. Terminal screenshot of `dbt debug` and successful build/test summary.
3. Snapshot query showing `DBT_VALID_FROM` and `DBT_VALID_TO`.
4. dbt lineage screenshot showing sources → staging → dimensions/fact → exposure.
