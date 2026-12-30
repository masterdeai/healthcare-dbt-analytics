HEALTHCARE DBT PRODUCTION-READY REVISED PACKAGE

Purpose:
A production-style dbt Cloud project for the Healthcare Analytics main project.

Architecture:
RAW -> source() -> STAGING views -> SCD2 snapshots -> dimensions
     -> incremental facts -> analytical marts

Environment awareness:
The source database is target.database, so the same project can point to:
HEALTHCARE_DEV / HEALTHCARE_QA / HEALTHCARE_PROD
with the RAW source schema.

Materializations:
- staging: view
- SCD2 dimensions: snapshot source + table dimension
- reference dimensions: table
- facts: incremental MERGE
- marts: table
- date dimension: table

Dependencies:
- dbt-labs/dbt_utils 1.4.1 is declared in packages.yml.
- Run `dbt deps` before the first build.

Incremental behavior:
- fact_claims: unique_key claim_id; full source is selected for each MERGE.
- fact_claim_line: composite unique_key [claim_id, claim_line_number]; full source is selected for each MERGE.
- fact_claim_payment: unique_key payment_transaction_id; full source is selected for each MERGE.

The full-source MERGE is deliberate for this small, static teaching dataset. It prevents
late changes and previously NULL dimension keys from remaining stale because of a date
lookback. For large production data, replace it with reliable CDC/source updated_at logic.

Date dimension:
DIM_DATE now covers claim date, service date, adjudication date and payment date so it can act as a role-playing date dimension for all three fact processes.

SCD2:
Snapshots are used for patient, provider and insurance plan history. Dimensions derive effective_from,
effective_to and is_current from snapshot metadata.

Payment logic:
REVERSAL transactions are represented as negative signed_payment_amount; PAYMENT transactions are positive.
Claim-level financial marts aggregate payments by CLAIM_ID before joining to claim facts to prevent fan-out.

Cloud workflow:
1. Connect repository to dbt Cloud.
2. Configure DEV -> HEALTHCARE_DEV.
3. Run dbt deps, dbt debug, dbt parse, dbt ls.
4. Run `dbt snapshot` in DEV to create/update SCD2 snapshot records.
5. Run `dbt build --full-refresh` in DEV for the initial clean rebuild of models.
6. Run `dbt test` and validate fact foreign-key coverage plus financial reconciliation.
7. Promote the same Git code to QA -> HEALTHCARE_QA, repeat snapshot/build/test.
8. Promote to PROD -> HEALTHCARE_PROD only after QA sign-off.

Note: `--full-refresh` rebuilds dbt incremental models. It does not delete RAW source tables.

Do not commit:
- profiles.yml
- passwords
- tokens
- private keys
- generated target/ or dbt_packages/ directories

The included .gitignore protects common local dbt/editor artifacts.
