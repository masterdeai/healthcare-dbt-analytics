{{ config(materialized='table', schema='MARTS') }}

select
    f.claim_line_fact_key,
    f.claim_id,
    f.claim_line_number,
    p.patient_id,
    p.patient_name,
    pr.provider_id,
    pr.provider_name,
    ip.plan_id,
    ip.plan_name,
    proc.procedure_code,
    proc.procedure_name,
    proc.procedure_category,
    d.diagnosis_code,
    d.diagnosis_description,
    d.diagnosis_category,
    f.service_date_key,
    f.billed_amount,
    f.allowed_amount,
    f.approved_amount,
    f.insurance_responsibility,
    f.patient_responsibility,
    f.billed_amount - f.approved_amount as unapproved_amount,
    f.allowed_amount - f.approved_amount as disallowed_amount
from {{ ref('fact_claim_line') }} f
left join {{ ref('dim_patient') }} p on f.patient_key=p.patient_key
left join {{ ref('dim_provider') }} pr on f.provider_key=pr.provider_key
left join {{ ref('dim_insurance_plan') }} ip on f.plan_key=ip.plan_key
left join {{ ref('dim_procedure') }} proc on f.procedure_key=proc.procedure_key
left join {{ ref('dim_diagnosis') }} d on f.diagnosis_key=d.diagnosis_key
