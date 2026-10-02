{{ config(
    materialized='table',
    schema='MARTS'
) }}

with payment_summary as (
    select
        claim_id,
        sum(case when payer_type='INSURANCE' then signed_payment_amount else 0 end) as insurance_paid,
        sum(case when payer_type='PATIENT' then signed_payment_amount else 0 end) as patient_paid,
        sum(signed_payment_amount) as total_actual_paid,
        count(*) as payment_transaction_count
    from {{ ref('fact_claim_payment') }}
    group by claim_id
)
select
    f.claim_fact_key,
    f.claim_id,
    p.patient_id,
    p.patient_name,
    pr.provider_id,
    pr.provider_name,
    ip.plan_id,
    ip.plan_name,
    cs.claim_status_code,
    cs.claim_status_description,
    f.claim_date_key,
    f.service_date_key,
    f.adjudication_date_key,
    f.billed_amount,
    f.allowed_amount,
    f.approved_amount,
    f.insurance_responsibility,
    f.patient_responsibility,
    coalesce(ps.insurance_paid,0) as insurance_paid,
    coalesce(ps.patient_paid,0) as patient_paid,
    coalesce(ps.total_actual_paid,0) as total_actual_paid,
    coalesce(ps.payment_transaction_count,0) as payment_transaction_count,
    f.approved_amount - coalesce(ps.total_actual_paid,0) as outstanding_balance,
    f.processing_days
from {{ ref('fact_claims') }} f
left join {{ ref('dim_patient') }} p on f.patient_key=p.patient_key
left join {{ ref('dim_provider') }} pr on f.provider_key=pr.provider_key
left join {{ ref('dim_insurance_plan') }} ip on f.plan_key=ip.plan_key
left join {{ ref('dim_claim_status') }} cs on f.claim_status_key=cs.claim_status_key
left join payment_summary ps on f.claim_id=ps.claim_id
