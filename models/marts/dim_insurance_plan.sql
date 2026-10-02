{{ config(materialized='table', schema='MARTS') }}

select
    {{ dbt_utils.generate_surrogate_key(['plan_id', 'dbt_valid_from']) }} as plan_key,
    plan_id,
    plan_name,
    plan_type,
    deductible_amount,
    copay_amount,
    coinsurance_percent,
    dbt_valid_from as effective_from,
    coalesce(dbt_valid_to, to_timestamp_ntz('9999-12-31')) as effective_to,
    case when dbt_valid_to is null then true else false end as is_current
from {{ ref('snap_dim_insurance_plan') }}
