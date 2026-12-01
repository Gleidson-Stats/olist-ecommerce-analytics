-- Tabela fato no grão de pedido: valores, entrega e satisfação.
with orders as (
    select * from {{ ref('stg_olist__orders') }}
),

customers as (
    select * from {{ ref('stg_olist__customers') }}
)

select
    o.order_id,
    c.customer_unique_id,
    o.order_status,
    o.order_status = 'delivered' and o.delivered_to_customer_at is not null as is_delivered,
    o.purchased_at,
    date_trunc('month', o.purchased_at)::date                   as purchase_month,
    o.approved_at,
    o.delivered_to_carrier_at,
    o.delivered_to_customer_at,
    o.estimated_delivery_at,
    c.city                                                      as customer_city,
    c.state                                                     as customer_state,

    coalesce(i.items_qty, 0)                                    as items_qty,
    i.distinct_sellers,
    coalesce(i.items_value, 0)                                  as items_value,
    coalesce(i.freight_value, 0)                                as freight_value,
    coalesce(i.items_value, 0) + coalesce(i.freight_value, 0)   as gross_value,
    p.payment_value,
    p.main_payment_type,
    p.max_installments,
    p.used_voucher,

    -- Prazos em dias (com fração), só para pedidos efetivamente entregues
    extract(epoch from o.delivered_to_customer_at - o.purchased_at) / 86400.0          as delivery_days,
    extract(epoch from o.estimated_delivery_at - o.purchased_at) / 86400.0             as estimated_days,
    extract(epoch from o.delivered_to_customer_at - o.estimated_delivery_at) / 86400.0 as delay_days,
    o.delivered_to_customer_at::date > o.estimated_delivery_at::date                   as is_late,

    r.review_score,
    r.has_comment                                               as review_has_comment
from orders as o
inner join customers as c on o.customer_id = c.customer_id
left join {{ ref('int_order_items__by_order') }} as i on o.order_id = i.order_id
left join {{ ref('int_order_payments__by_order') }} as p on o.order_id = p.order_id
left join {{ ref('int_order_reviews__latest') }} as r on o.order_id = r.order_id
