{{ config(materialized='view') }}

select
    trim(claim_id) as claim_id,
    claim_line_number,
    trim(patient_id) as patient_id,
    trim(provider_id) as provider_id,
    trim(plan_id) as plan_id,
    procedure_id,
    diagnosis_id,
    service_date,
    billed_amount,
    allowed_amount,
    approved_amount,
    insurance_responsibility,
    patient_responsibility
from {{ source('healthcare', 'CLAIM_LINES_RAW') }}
