# SCD Type 2 Validation

After the first successful `dbt snapshot`, run the following in Snowflake to simulate a customer change:

```sql
UPDATE UCI237_DB.RAW.RAW_CUSTOMERS
SET CITY = 'Austin',
    STATE = 'TX',
    UPDATED_AT = '2026-07-27 10:00:00',
    LOADED_AT = CURRENT_TIMESTAMP()
WHERE CUSTOMER_ID = '1001';
```

Then run:

```powershell
dbt run --select stg_customers
dbt snapshot --select customers_snapshot
dbt run --select dim_customers
```

Validate the two versions:

```sql
SELECT
    CUSTOMER_ID,
    CITY,
    STATE,
    DBT_VALID_FROM,
    DBT_VALID_TO
FROM UCI237_DB.SNAPSHOTS.CUSTOMERS_SNAPSHOT
WHERE CUSTOMER_ID = 1001
ORDER BY DBT_VALID_FROM;
```

Expected result: the old version has a populated `DBT_VALID_TO`; the latest version has `DBT_VALID_TO` as `NULL`.
