{{ config(materialized='view') }}

select
    trim(claim_id) as claim_id,
    trim(patient_id) as patient_id,
    trim(provider_id) as provider_id,
    trim(plan_id) as plan_id,
    upper(trim(claim_status_code)) as claim_status_code,
    claim_date,
    service_date,
    adjudication_date,
    billed_amount,
    allowed_amount,
    approved_amount,
    insurance_responsibility,
    patient_responsibility,
    datediff('day', service_date, adjudication_date) as processing_days
from {{ source('healthcare', 'CLAIMS_RAW') }}
