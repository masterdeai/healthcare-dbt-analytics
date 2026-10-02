{{ config(materialized='view') }}

select
    trim(patient_id) as patient_id,
    trim(patient_name) as patient_name,
    date_of_birth,
    upper(trim(gender)) as gender,
    trim(city) as city,
    trim(state) as state,
    trim(zip_code) as zip_code
from {{ source('healthcare', 'PATIENTS_RAW') }}
