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
    p.patient_key,
    pr.provider_key,
    ip.plan_key,
    proc.procedure_key,
    d.diagnosis_key,
    to_number(to_char(l.service_date, 'YYYYMMDD')) as service_date_key,
    l.billed_amount,
    l.allowed_amount,
    l.approved_amount,
    l.insurance_responsibility,
    l.patient_responsibility
from {{ ref('stg_claim_lines') }} l
left join {{ ref('dim_patient') }} p
    on l.patient_id = p.patient_id
   and l.service_date >= to_date(p.effective_from)
   and l.service_date < to_date(p.effective_to)
left join {{ ref('dim_provider') }} pr
    on l.provider_id = pr.provider_id
   and l.service_date >= to_date(pr.effective_from)
   and l.service_date < to_date(pr.effective_to)
left join {{ ref('dim_insurance_plan') }} ip
    on l.plan_id = ip.plan_id
   and l.service_date >= to_date(ip.effective_from)
   and l.service_date < to_date(ip.effective_to)
left join {{ ref('dim_procedure') }} proc
    on l.procedure_id = proc.procedure_id
left join {{ ref('dim_diagnosis') }} d
    on l.diagnosis_id = d.diagnosis_id

{% if is_incremental() %}
where l.service_date >= (
    select dateadd(
        day,
        -3,
        coalesce(
            to_date(to_varchar(max(service_date_key)), 'YYYYMMDD'),
            to_date('1900-01-01')
        )
    )
    from {{ this }}
)
{% endif %}
