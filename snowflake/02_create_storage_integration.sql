-- UCI-237: Secure Snowflake-to-S3 integration
-- EDIT the two placeholders before running.

USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE STORAGE INTEGRATION UCI237_S3_INT
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = '<AWS_ROLE_ARN>'
  STORAGE_ALLOWED_LOCATIONS = ('s3://<BUCKET_NAME>/uci237/raw/');

-- Copy STORAGE_AWS_IAM_USER_ARN and STORAGE_AWS_EXTERNAL_ID from this output.
-- Put those values in aws/snowflake-trust-policy.template.json, update the AWS IAM role trust policy,
-- and then continue with 03_create_stage_and_load.sql.
DESC INTEGRATION UCI237_S3_INT;
