{{ config(materialized='view') }}

select
    trim(plan_id) as plan_id,
    trim(plan_name) as plan_name,
    upper(trim(plan_type)) as plan_type,
    deductible_amount,
    copay_amount,
    coinsurance_percent
from {{ source('healthcare', 'INSURANCE_PLAN_RAW') }}
