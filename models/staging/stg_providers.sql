{{ config(materialized='view') }}

select
    trim(provider_id) as provider_id,
    trim(provider_name) as provider_name,
    trim(provider_type) as provider_type,
    trim(specialty) as specialty,
    trim(city) as city,
    trim(state) as state,
    upper(trim(network_status)) as network_status
from {{ source('healthcare', 'PROVIDERS_RAW') }}
