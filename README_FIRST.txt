HEALTHCARE ANALYTICS — CLEAN DBT REBUILD

Use this repository with the existing HEALTHCARE_DB.RAW tables.

DEV execution order:
  dbt deps
  dbt debug
  dbt parse
  dbt snapshot
  dbt build --full-refresh

This project has UNKNOWN dimension members and fact-side key fallback joins to prevent NULL foreign keys for unmatched source business keys.

No RAW reset script is included. dbt --full-refresh does not recreate RAW tables.

Static checks have been performed; Snowflake runtime validation remains necessary in DEV. Do not promote or merge until all dbt tests pass.
