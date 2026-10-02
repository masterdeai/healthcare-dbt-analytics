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
    dp.patient_key,
    pr.provider_key,
    ip.plan_key,
    to_number(to_char(p.payment_date, 'YYYYMMDD')) as payment_date_key,
    p.payer_type,
    p.transaction_type,
    p.payment_amount,
    p.adjustment_amount,
    p.signed_payment_amount
from {{ ref('stg_claim_payments') }} p
left join {{ ref('dim_patient') }} dp
    on p.patient_id = dp.patient_id
   and p.payment_date >= to_date(dp.effective_from)
   and p.payment_date < to_date(dp.effective_to)
left join {{ ref('dim_provider') }} pr
    on p.provider_id = pr.provider_id
   and p.payment_date >= to_date(pr.effective_from)
   and p.payment_date < to_date(pr.effective_to)
left join {{ ref('dim_insurance_plan') }} ip
    on p.plan_id = ip.plan_id
   and p.payment_date >= to_date(ip.effective_from)
   and p.payment_date < to_date(ip.effective_to)

{% if is_incremental() %}
where p.payment_date >= (
    select dateadd(
        day,
        -3,
        coalesce(
            to_date(to_varchar(max(payment_date_key)), 'YYYYMMDD'),
            to_date('1900-01-01')
        )
    )
    from {{ this }}
)
{% endif %}
