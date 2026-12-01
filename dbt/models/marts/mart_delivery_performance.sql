-- Desempenho logístico por UF do cliente e mês da compra (pedidos entregues).
select
    customer_state,
    purchase_month,
    count(*)                                                    as delivered_orders,
    avg((not is_late)::int)                                     as on_time_rate,
    avg(delivery_days)                                          as avg_delivery_days,
    avg(estimated_days)                                         as avg_estimated_days,
    avg(delay_days) filter (where is_late)                      as avg_delay_days_when_late,
    avg(review_score)                                           as avg_review_score,
    avg(review_score) filter (where is_late)                    as avg_review_score_late,
    avg(review_score) filter (where not is_late)                as avg_review_score_on_time,
    avg(freight_value / nullif(gross_value, 0))                 as avg_freight_share
from {{ ref('fct_orders') }}
where is_delivered
  and purchased_at >= '{{ var("analysis_start") }}'
  and purchased_at <  '{{ var("analysis_end") }}'
group by 1, 2
