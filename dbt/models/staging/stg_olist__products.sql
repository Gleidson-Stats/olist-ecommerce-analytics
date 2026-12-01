-- Os nomes de coluna "lenght" vêm com erro de digitação na fonte e são corrigidos aqui.
select
    p.product_id,
    p.product_category_name                         as category_name,
    coalesce(t.product_category_name_english,
             p.product_category_name, 'unknown')    as category_name_en,
    p.product_name_lenght::int                      as name_length,
    p.product_description_lenght::int               as description_length,
    p.product_photos_qty::int                       as photos_qty,
    p.product_weight_g::numeric                     as weight_g,
    p.product_length_cm::numeric                    as length_cm,
    p.product_height_cm::numeric                    as height_cm,
    p.product_width_cm::numeric                     as width_cm
from {{ source('olist', 'products') }} as p
left join {{ source('olist', 'product_category_name_translation') }} as t
    on p.product_category_name = t.product_category_name
