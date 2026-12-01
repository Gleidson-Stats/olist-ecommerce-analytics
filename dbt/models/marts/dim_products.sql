select
    p.product_id,
    p.category_name,
    p.category_name_en,
    p.photos_qty,
    p.weight_g,
    p.length_cm * p.height_cm * p.width_cm  as volume_cm3,
    count(i.order_id)                       as items_sold,
    sum(i.price)                            as revenue
from {{ ref('stg_olist__products') }} as p
left join {{ ref('stg_olist__order_items') }} as i on p.product_id = i.product_id
group by 1, 2, 3, 4, 5, 6
