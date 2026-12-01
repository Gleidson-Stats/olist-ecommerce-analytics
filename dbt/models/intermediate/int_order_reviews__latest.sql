-- Alguns pedidos têm mais de uma avaliação: mantemos a respondida por último.
select distinct on (order_id)
    order_id,
    review_id,
    review_score,
    comment_message is not null as has_comment,
    created_at                  as review_created_at
from {{ ref('stg_olist__order_reviews') }}
order by order_id, answered_at desc, review_id
