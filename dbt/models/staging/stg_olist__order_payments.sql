select
    order_id,
    payment_sequential::int             as payment_sequential,
    payment_type,
    -- Parcelamento 0 aparece em 2 registros: tratado como pagamento à vista
    greatest(payment_installments::int, 1) as installments,
    payment_value::numeric(12, 2)       as payment_value
from {{ source('olist', 'order_payments') }}
