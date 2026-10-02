{{ config(materialized='view') }}

select
    procedure_id,
    trim(procedure_code) as procedure_code,
    trim(procedure_name) as procedure_name,
    trim(procedure_category) as procedure_category
from {{ source('healthcare', 'PROCEDURES_RAW') }}
