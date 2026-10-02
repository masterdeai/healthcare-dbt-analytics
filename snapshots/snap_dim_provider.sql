{% snapshot snap_dim_provider %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='provider_id',
        strategy='check',
        check_cols=[
            'provider_name',
            'provider_type',
            'specialty',
            'city',
            'state',
            'network_status'
        ],
        invalidate_hard_deletes=True
    )
}}

select
    provider_id,
    provider_name,
    provider_type,
    specialty,
    city,
    state,
    network_status
from {{ ref('stg_providers') }}

{% endsnapshot %}
