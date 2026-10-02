{{ config(
    materialized='table',
    schema='MARTS'
) }}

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
