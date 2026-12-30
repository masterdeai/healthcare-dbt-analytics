# Healthcare Analytics dbt — Clean Repository

## Scope
This repository contains the dbt project only. It starts from the existing Snowflake RAW tables in `HEALTHCARE_DB.RAW`.
**It does not contain a `CREATE OR REPLACE DATABASE/SCHEMA/TABLE` RAW reset script. Do not reset RAW as part of the dbt rebuild.**

## Build in dbt Cloud Studio (DEV)
1. Select the intended DEV branch and DEV environment/target.
2. Run `dbt deps`
3. Run `dbt debug`
4. Run `dbt parse`
5. Run `dbt snapshot`
6. Run `dbt build --full-refresh`

After the build, review all tests. `--full-refresh` recreates dbt incremental fact models; it does not delete or recreate RAW tables.

## Model behavior
- Staging models are views under the `STAGING` schema.
- Snapshots are stored under `SNAPSHOTS` and historize patient/provider/insurance-plan attributes.
- Marts are under `MARTS`.
- Dimensions include an explicit `UNKNOWN` member. Fact models use it when a source business key has no matching current dimension record. This prevents NULL foreign keys while preserving unmatched source rows for data-quality review.
- Fact tables retain incremental MERGE materialization and select all source records on each run, so dimension-key changes can be refreshed by the next full-source merge.

## Important
- This repository has been statically reviewed (YAML parse and file-level checks), but has **not** been executed against your Snowflake account. Run it in DEV and inspect the test output before merging/promoting.
- Do not delete the GitHub `main` branch. Safer: create a backup branch, then commit these files to a replacement branch and open a PR. If you choose to replace files directly, preserve repo settings, branch protections, and any existing work.
