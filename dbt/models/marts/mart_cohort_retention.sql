-- Retenção mensal por coorte: a coorte é o mês da primeira compra de cada cliente.
with orders as (
    select customer_unique_id, purchase_month
    from {{ ref('fct_orders') }}
    where order_status not in ('canceled', 'unavailable')
      and purchased_at >= '{{ var("analysis_start") }}'
      and purchased_at <  '{{ var("analysis_end") }}'
),

first_purchase as (
    select customer_unique_id, min(purchase_month) as cohort_month
    from orders
    group by 1
),

activity as (
    select distinct
        f.cohort_month,
        o.customer_unique_id,
        (extract(year from age(o.purchase_month, f.cohort_month)) * 12
         + extract(month from age(o.purchase_month, f.cohort_month)))::int as months_since_first
    from orders as o
    inner join first_purchase as f using (customer_unique_id)
),

cohort_size as (
    select cohort_month, count(*) as cohort_customers
    from first_purchase
    group by 1
)

select
    a.cohort_month,
    a.months_since_first,
    s.cohort_customers,
    count(distinct a.customer_unique_id)                                  as active_customers,
    count(distinct a.customer_unique_id)::numeric / s.cohort_customers    as retention_rate
from activity as a
inner join cohort_size as s using (cohort_month)
group by 1, 2, 3
