{{ config(
    materialized='incremental',
    unique_key='payment_transaction_id',
    incremental_strategy='merge',
    on_schema_change='sync_all_columns'
) }}

select
    {{ dbt_utils.generate_surrogate_key(['p.payment_transaction_id']) }} as payment_fact_key,
    p.payment_transaction_id,
    p.claim_id,
    coalesce(dp.patient_key, dpu.patient_key) as patient_key,
    coalesce(pr.provider_key, pru.provider_key) as provider_key,
    coalesce(ip.plan_key, ipu.plan_key) as plan_key,
    to_number(to_char(p.payment_date, 'YYYYMMDD')) as payment_date_key,
    p.payer_type,
    p.transaction_type,
    p.payment_amount,
    p.adjustment_amount,
    p.signed_payment_amount
from {{ ref('stg_claim_payments') }} p
left join {{ ref('dim_patient') }} dp
    on p.patient_id = dp.patient_id
   and dp.is_current = true
left join {{ ref('dim_provider') }} pr
    on p.provider_id = pr.provider_id
   and pr.is_current = true
left join {{ ref('dim_insurance_plan') }} ip
    on p.plan_id = ip.plan_id
   and ip.is_current = true

-- Full-source MERGE: re-evaluate every source row and its dimension keys on each run.

left join {{ ref('dim_patient') }} dpu
    on dpu.patient_id = 'UNKNOWN'
left join {{ ref('dim_provider') }} pru
    on pru.provider_id = 'UNKNOWN'
left join {{ ref('dim_insurance_plan') }} ipu
    on ipu.plan_id = 'UNKNOWN'
