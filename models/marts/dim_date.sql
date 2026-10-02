{{ config(materialized='table', schema='MARTS') }}

with all_dates as (
    select claim_date as full_date from {{ ref('stg_claims') }}
    union all
    select service_date from {{ ref('stg_claims') }}
    union all
    select adjudication_date from {{ ref('stg_claims') }}
    union all
    select payment_date from {{ ref('stg_claim_payments') }}
),

date_bounds as (
    select
        min(full_date) as min_date,
        max(full_date) as max_date
    from all_dates
    where full_date is not null
),

date_spine as (
    select
        dateadd(day, seq4(), min_date) as full_date
    from date_bounds,
         table(generator(rowcount => 5000))
)

select
    to_number(to_char(full_date, 'YYYYMMDD')) as date_key,
    full_date,
    day(full_date) as day_num,
    dayname(full_date) as day_name,
    dayofweek(full_date) as day_of_week,
    weekofyear(full_date) as week_of_year,
    month(full_date) as month_num,
    monthname(full_date) as month_name,
    quarter(full_date) as quarter_num,
    year(full_date) as year_num,
    iff(dayofweek(full_date) in (0, 6), true, false) as is_weekend
from date_spine
where full_date <= (select max_date from date_bounds)
