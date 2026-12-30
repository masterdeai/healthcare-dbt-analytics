{{ config(materialized='table', schema='MARTS') }}

with historized as (
    select
        {{ dbt_utils.generate_surrogate_key(['patient_id', 'dbt_valid_from']) }} as patient_key,
        patient_id,
        patient_name,
        date_of_birth,
        gender,
        city,
        state,
        zip_code,
        dbt_valid_from as effective_from,
        coalesce(dbt_valid_to, to_timestamp_ntz('9999-12-31')) as effective_to,
        case when dbt_valid_to is null then true else false end as is_current
    from {{ ref('snap_dim_patient') }}
),
unknown_member as (
    select
        {{ dbt_utils.generate_surrogate_key(["'UNKNOWN'"]) }} as patient_key,
        'UNKNOWN' as patient_id,
        'Unknown Patient' as patient_name,
        to_date('1900-01-01') as date_of_birth,
        'UNKNOWN' as gender,
        'UNKNOWN' as city,
        'UNKNOWN' as state,
        'UNKNOWN' as zip_code,
        to_timestamp_ntz('1900-01-01') as effective_from,
        to_timestamp_ntz('9999-12-31') as effective_to,
        true as is_current
)
select * from historized
union all
select * from unknown_member
