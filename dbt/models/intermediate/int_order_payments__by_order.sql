-- Uma linha por pedido. A forma de pagamento principal é a de maior valor.
with ranked as (
    select
        *,
        row_number() over (
            partition by order_id order by payment_value desc, payment_sequential
        ) as rn
    from {{ ref('stg_olist__order_payments') }}
)

select
    order_id,
    sum(payment_value)                              as payment_value,
    count(*)                                        as payment_methods_qty,
    max(payment_type) filter (where rn = 1)         as main_payment_type,
    max(installments)                               as max_installments,
    bool_or(payment_type = 'voucher')               as used_voucher
from ranked
group by 1
