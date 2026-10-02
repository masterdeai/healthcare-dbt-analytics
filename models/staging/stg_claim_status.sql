{{ config(materialized='view') }}

select
    upper(trim(claim_status_code)) as claim_status_code,
    trim(claim_status_description) as claim_status_description
from {{ source('healthcare', 'CLAIM_STATUS_RAW') }}
