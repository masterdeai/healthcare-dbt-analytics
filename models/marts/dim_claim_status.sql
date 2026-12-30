{{ config(materialized='table', schema='MARTS') }}

with source_rows as (
    select
        row_number() over (order by claim_status_code) as claim_status_key,
        claim_status_code,
        claim_status_description
    from {{ ref('stg_claim_status') }}
),
unknown_row as (
    select
        -1 as claim_status_key,
        'UNKNOWN' as claim_status_code,
        'Unknown Claim Status' as claim_status_description
)
select * from source_rows
union all
select * from unknown_row
