-- Uma linha por pessoa (customer_unique_id), com o endereço do pedido mais recente.
with orders as (
    select * from {{ ref('fct_orders') }}
),

latest as (
    select distinct on (customer_unique_id)
        customer_unique_id, customer_city, customer_state
    from orders
    order by customer_unique_id, purchased_at desc
)

select
    o.customer_unique_id,
    l.customer_city                                     as city,
    l.customer_state                                    as state,
    min(o.purchased_at)                                 as first_order_at,
    max(o.purchased_at)                                 as last_order_at,
    count(*)                                            as orders_qty,
    count(*) filter (where o.is_delivered)              as delivered_orders_qty,
    sum(o.gross_value) filter (where o.is_delivered)    as delivered_value,
    avg(o.review_score)                                 as avg_review_score
from orders as o
inner join latest as l using (customer_unique_id)
group by 1, 2, 3
