{{ config(materialized='view') }}

select
    diagnosis_id,
    trim(diagnosis_code) as diagnosis_code,
    trim(diagnosis_description) as diagnosis_description,
    trim(diagnosis_category) as diagnosis_category
from {{ source('healthcare', 'DIAGNOSIS_RAW') }}
