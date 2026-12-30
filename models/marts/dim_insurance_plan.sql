{{ config(materialized='table', schema='MARTS') }}

with historized as (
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
),
unknown_member as (
    select
        {{ dbt_utils.generate_surrogate_key(["'UNKNOWN'"]) }} as plan_key,
        'UNKNOWN' as plan_id,
        'Unknown Insurance Plan' as plan_name,
        'UNKNOWN' as plan_type,
        0::number(12,2) as deductible_amount,
        0::number(12,2) as copay_amount,
        0::number(5,2) as coinsurance_percent,
        to_timestamp_ntz('1900-01-01') as effective_from,
        to_timestamp_ntz('9999-12-31') as effective_to,
        true as is_current
)
select * from historized
union all
select * from unknown_member
