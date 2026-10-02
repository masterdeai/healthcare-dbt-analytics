{% snapshot snap_dim_insurance_plan %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='plan_id',
        strategy='check',
        check_cols=[
            'plan_name',
            'plan_type',
            'deductible_amount',
            'copay_amount',
            'coinsurance_percent'
        ],
        invalidate_hard_deletes=True
    )
}}

select
    plan_id,
    plan_name,
    plan_type,
    deductible_amount,
    copay_amount,
    coinsurance_percent
from {{ ref('stg_insurance_plan') }}

{% endsnapshot %}
