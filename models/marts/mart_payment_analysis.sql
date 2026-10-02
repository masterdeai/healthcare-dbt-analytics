{{ config(materialized='table', schema='MARTS') }}

select
    f.payment_fact_key,
    f.payment_transaction_id,
    f.claim_id,
    p.patient_id,
    p.patient_name,
    pr.provider_id,
    pr.provider_name,
    ip.plan_id,
    ip.plan_name,
    f.payment_date_key,
    f.payer_type,
    f.transaction_type,
    f.payment_amount,
    f.adjustment_amount,
    f.signed_payment_amount
from {{ ref('fact_claim_payment') }} f
left join {{ ref('dim_patient') }} p on f.patient_key=p.patient_key
left join {{ ref('dim_provider') }} pr on f.provider_key=pr.provider_key
left join {{ ref('dim_insurance_plan') }} ip on f.plan_key=ip.plan_key
