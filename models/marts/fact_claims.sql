{{ config(
    materialized='incremental',
    unique_key='claim_id',
    incremental_strategy='merge',
    on_schema_change='sync_all_columns'
) }}

select
    {{ dbt_utils.generate_surrogate_key(['c.claim_id']) }} as claim_fact_key,
    c.claim_id,
    p.patient_key,
    pr.provider_key,
    ip.plan_key,
    cs.claim_status_key,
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
   and c.service_date >= to_date(p.effective_from)
   and c.service_date < to_date(p.effective_to)
left join {{ ref('dim_provider') }} pr
    on c.provider_id = pr.provider_id
   and c.service_date >= to_date(pr.effective_from)
   and c.service_date < to_date(pr.effective_to)
left join {{ ref('dim_insurance_plan') }} ip
    on c.plan_id = ip.plan_id
   and c.service_date >= to_date(ip.effective_from)
   and c.service_date < to_date(ip.effective_to)
left join {{ ref('dim_claim_status') }} cs
    on c.claim_status_code = cs.claim_status_code

{% if is_incremental() %}
where c.service_date >= (
    select dateadd(
        day,
        -7,
        coalesce(
            to_date(to_varchar(max(service_date_key)), 'YYYYMMDD'),
            to_date('1900-01-01')
        )
    )
    from {{ this }}
)
{% endif %}
