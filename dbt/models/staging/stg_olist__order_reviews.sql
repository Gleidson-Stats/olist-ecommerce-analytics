-- O mesmo review_id pode aparecer em mais de um pedido, e alguns pedidos têm mais
-- de uma avaliação. A chave desta tabela é o par (review_id, order_id).
select
    review_id,
    order_id,
    review_score::int                   as review_score,
    nullif(trim(review_comment_title), '')   as comment_title,
    nullif(trim(review_comment_message), '') as comment_message,
    review_creation_date::timestamp     as created_at,
    review_answer_timestamp::timestamp  as answered_at
from {{ source('olist', 'order_reviews') }}
