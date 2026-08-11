{% docs uci237_overview %}
# UCI-237 Modern ELT Pipeline

Raw customer, product, and order CSV files are uploaded to AWS S3. Snowflake loads them through a secure external stage and `COPY INTO`. dbt then creates typed staging views, SCD Type 2 customer history, reusable dimensions, and an incremental order fact table. Automated tests validate keys, relationships, allowed statuses, and non-negative amounts.
{% enddocs %}
