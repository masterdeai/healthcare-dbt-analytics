{{ config(materialized='table', schema='MARTS') }}

with source_rows as (
    select
        procedure_id as procedure_key,
        procedure_id,
        procedure_code,
        procedure_name,
        procedure_category
    from {{ ref('stg_procedures') }}
),
unknown_row as (
    select
        -1 as procedure_key,
        -1 as procedure_id,
        'UNKNOWN' as procedure_code,
        'Unknown Procedure' as procedure_name,
        'UNKNOWN' as procedure_category
)
select * from source_rows
union all
select * from unknown_row
