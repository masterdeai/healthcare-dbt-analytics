{{ config(materialized='table', schema='MARTS') }}

select
    procedure_id as procedure_key,
    procedure_id,
    procedure_code,
    procedure_name,
    procedure_category
from {{ ref('stg_procedures') }}
