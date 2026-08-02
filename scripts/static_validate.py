from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = [
    "dbt_project.yml",
    "profiles.yml.example",
    "models/staging/_sources.yml",
    "models/staging/stg_customers.sql",
    "models/staging/stg_products.sql",
    "models/staging/stg_orders.sql",
    "models/marts/dimensions/dim_customers.sql",
    "models/marts/dimensions/dim_products.sql",
    "models/marts/facts/fct_orders.sql",
    "snapshots/customers_snapshot.sql",
    "tests/assert_order_total_non_negative.sql",
    "snowflake/01_create_base_objects.sql",
    "snowflake/02_create_storage_integration.sql",
    "snowflake/03_create_stage_and_load.sql",
]

missing = [p for p in REQUIRED if not (ROOT / p).exists()]
if missing:
    print("Missing required files:")
    for p in missing:
        print(f"  - {p}")
    sys.exit(1)

sql_text = "\n".join(p.read_text(encoding="utf-8") for p in ROOT.rglob("*.sql"))
checks = {
    "source() usage": r"source\('",
    "ref() usage": r"ref\('",
    "incremental materialization": r"materialized\s*=\s*['\"]incremental",
    "is_incremental() filter": r"is_incremental\(\)",
    "snapshot block": r"{%\s*snapshot\s+",
    "S3 COPY INTO": r"COPY\s+INTO\s+RAW_(CUSTOMERS|PRODUCTS|ORDERS)",
}

failed = []
for label, pattern in checks.items():
    if not re.search(pattern, sql_text, flags=re.IGNORECASE):
        failed.append(label)

if failed:
    print("Static validation failed:")
    for label in failed:
        print(f"  - {label}")
    sys.exit(1)

print("Static repository validation passed.")
print("This only validates project structure and code patterns.")
print("Run Snowflake COPY, dbt run, dbt snapshot, dbt test, and dbt docs generate for execution evidence.")
