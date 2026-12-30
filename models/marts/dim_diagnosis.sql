{{ config(materialized='table', schema='MARTS') }}

with source_rows as (
    select
        diagnosis_id as diagnosis_key,
        diagnosis_id,
        diagnosis_code,
        diagnosis_description,
        diagnosis_category
    from {{ ref('stg_diagnosis') }}
),
unknown_row as (
    select
        -1 as diagnosis_key,
        -1 as diagnosis_id,
        'UNKNOWN' as diagnosis_code,
        'Unknown Diagnosis' as diagnosis_description,
        'UNKNOWN' as diagnosis_category
)
select * from source_rows
union all
select * from unknown_row
