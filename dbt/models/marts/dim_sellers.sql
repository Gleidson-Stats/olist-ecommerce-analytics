select
    s.seller_id,
    s.city,
    s.state,
    g.latitude,
    g.longitude,
    count(distinct i.order_id)  as orders_qty,
    sum(i.price)                as revenue
from {{ ref('stg_olist__sellers') }} as s
left join {{ ref('stg_olist__geolocation') }} as g on s.zip_code_prefix = g.zip_code_prefix
left join {{ ref('stg_olist__order_items') }} as i on s.seller_id = i.seller_id
group by 1, 2, 3, 4, 5
