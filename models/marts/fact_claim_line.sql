
{{ config(
    materialized='incremental',
    unique_key=['claim_id', 'claim_line_number'],
    incremental_strategy='merge',
    on_schema_change='sync_all_columns'
) }}

select
    {{ dbt_utils.generate_surrogate_key(['l.claim_id', 'l.claim_line_number']) }} as claim_line_fact_key,
    l.claim_id,
    l.claim_line_number,
    coalesce(p.patient_key, pu.patient_key) as patient_key,
    coalesce(pr.provider_key, pru.provider_key) as provider_key,
    coalesce(ip.plan_key, ipu.plan_key) as plan_key,
    coalesce(proc.procedure_key, procu.procedure_key) as procedure_key,
    coalesce(d.diagnosis_key, du.diagnosis_key) as diagnosis_key,
    to_number(to_char(l.service_date, 'YYYYMMDD')) as service_date_key,
    l.billed_amount,
    l.allowed_amount,
    l.approved_amount,
    l.insurance_responsibility,
    l.patient_responsibility

from {{ ref('stg_claim_lines') }} l

left join {{ ref('dim_patient') }} p
    on l.patient_id = p.patient_id
   and p.is_current = true

left join {{ ref('dim_provider') }} pr
    on l.provider_id = pr.provider_id
   and pr.is_current = true

left join {{ ref('dim_insurance_plan') }} ip
    on l.plan_id = ip.plan_id
   and ip.is_current = true

left join {{ ref('dim_procedure') }} proc
    on l.procedure_id = proc.procedure_id

left join {{ ref('dim_diagnosis') }} d
    on l.diagnosis_id = d.diagnosis_id

left join {{ ref('dim_patient') }} pu
    on pu.patient_id = 'UNKNOWN'
left join {{ ref('dim_provider') }} pru
    on pru.provider_id = 'UNKNOWN'
left join {{ ref('dim_insurance_plan') }} ipu
    on ipu.plan_id = 'UNKNOWN'
left join {{ ref('dim_procedure') }} procu
    on procu.procedure_id = -1
left join {{ ref('dim_diagnosis') }} du
    on du.diagnosis_id = -1
