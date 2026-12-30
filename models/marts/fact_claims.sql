{{ config(
    materialized='incremental',
    unique_key='claim_id',
    incremental_strategy='merge',
    on_schema_change='sync_all_columns'
) }}

select
    {{ dbt_utils.generate_surrogate_key(['c.claim_id']) }} as claim_fact_key,
    c.claim_id,
    coalesce(p.patient_key, pu.patient_key) as patient_key,
    coalesce(pr.provider_key, pru.provider_key) as provider_key,
    coalesce(ip.plan_key, ipu.plan_key) as plan_key,
    coalesce(cs.claim_status_key, csu.claim_status_key) as claim_status_key,
    to_number(to_char(c.claim_date, 'YYYYMMDD')) as claim_date_key,
    to_number(to_char(c.service_date, 'YYYYMMDD')) as service_date_key,
    to_number(to_char(c.adjudication_date, 'YYYYMMDD')) as adjudication_date_key,
    c.billed_amount,
    c.allowed_amount,
    c.approved_amount,
    c.insurance_responsibility,
    c.patient_responsibility,
    c.processing_days
from {{ ref('stg_claims') }} c
left join {{ ref('dim_patient') }} p
    on c.patient_id = p.patient_id
   and p.is_current = true
left join {{ ref('dim_provider') }} pr
    on c.provider_id = pr.provider_id
   and pr.is_current = true
left join {{ ref('dim_insurance_plan') }} ip
    on c.plan_id = ip.plan_id
  and ip.is_current = true
left join {{ ref('dim_claim_status') }} cs
    on c.claim_status_code = cs.claim_status_code

-- Full-source MERGE: re-evaluate every source row and its dimension keys on each run.

left join {{ ref('dim_patient') }} pu
    on pu.patient_id = 'UNKNOWN'
left join {{ ref('dim_provider') }} pru
    on pru.provider_id = 'UNKNOWN'
left join {{ ref('dim_insurance_plan') }} ipu
    on ipu.plan_id = 'UNKNOWN'
left join {{ ref('dim_claim_status') }} csu
    on csu.claim_status_code = 'UNKNOWN'
