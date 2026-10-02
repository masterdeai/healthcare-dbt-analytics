{{ config(materialized='table', schema='MARTS') }}

select
    diagnosis_id as diagnosis_key,
    diagnosis_id,
    diagnosis_code,
    diagnosis_description,
    diagnosis_category
from {{ ref('stg_diagnosis') }}
