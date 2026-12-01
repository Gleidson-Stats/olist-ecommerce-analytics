-- Tabela fato no grão de item de pedido, para análises por produto, categoria e vendedor.
select
    i.order_id,
    i.order_item_id,
    o.customer_unique_id,
    o.purchased_at,
    o.purchase_month,
    o.order_status,
    i.product_id,
    pr.category_name_en,
    i.seller_id,
    s.state                         as seller_state,
    o.customer_state,
    i.price,
    i.freight_value,
    i.shipping_limit_at
from {{ ref('stg_olist__order_items') }} as i
inner join {{ ref('fct_orders') }} as o on i.order_id = o.order_id
left join {{ ref('stg_olist__products') }} as pr on i.product_id = pr.product_id
left join {{ ref('stg_olist__sellers') }} as s on i.seller_id = s.seller_id
