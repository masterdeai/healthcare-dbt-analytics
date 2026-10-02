{% snapshot snap_dim_patient %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='patient_id',
        strategy='check',
        check_cols=[
            'patient_name',
            'date_of_birth',
            'gender',
            'city',
            'state',
            'zip_code'
        ],
        invalidate_hard_deletes=True
    )
}}

select
    patient_id,
    patient_name,
    date_of_birth,
    gender,
    city,
    state,
    zip_code
from {{ ref('stg_patients') }}

{% endsnapshot %}
