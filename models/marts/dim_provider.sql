{{ config(materialized='table', schema='MARTS') }}

with historized as (
    select
        {{ dbt_utils.generate_surrogate_key(['provider_id', 'dbt_valid_from']) }} as provider_key,
        provider_id,
        provider_name,
        provider_type,
        specialty,
        city,
        state,
        network_status,
        dbt_valid_from as effective_from,
        coalesce(dbt_valid_to, to_timestamp_ntz('9999-12-31')) as effective_to,
        case when dbt_valid_to is null then true else false end as is_current
    from {{ ref('snap_dim_provider') }}
),
unknown_member as (
    select
        {{ dbt_utils.generate_surrogate_key(["'UNKNOWN'"]) }} as provider_key,
        'UNKNOWN' as provider_id,
        'Unknown Provider' as provider_name,
        'UNKNOWN' as provider_type,
        'UNKNOWN' as specialty,
        'UNKNOWN' as city,
        'UNKNOWN' as state,
        'UNKNOWN' as network_status,
        to_timestamp_ntz('1900-01-01') as effective_from,
        to_timestamp_ntz('9999-12-31') as effective_to,
        true as is_current
)
select * from historized
union all
select * from unknown_member
