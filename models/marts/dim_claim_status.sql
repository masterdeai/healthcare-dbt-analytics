{{ config(materialized='table', schema='MARTS') }}

select
    row_number() over (order by claim_status_code) as claim_status_key,
    claim_status_code,
    claim_status_description
from {{ ref('stg_claim_status') }}
