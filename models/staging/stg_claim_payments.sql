{{ config(materialized='view') }}

select
    trim(payment_transaction_id) as payment_transaction_id,
    trim(claim_id) as claim_id,
    trim(patient_id) as patient_id,
    trim(provider_id) as provider_id,
    trim(plan_id) as plan_id,
    payment_date,
    upper(trim(payer_type)) as payer_type,
    upper(trim(transaction_type)) as transaction_type,
    payment_amount,
    adjustment_amount,
    case
        when upper(trim(transaction_type)) = 'REVERSAL'
            then -payment_amount
        else payment_amount
    end as signed_payment_amount
from {{ source('healthcare', 'CLAIM_PAYMENTS_RAW') }}
