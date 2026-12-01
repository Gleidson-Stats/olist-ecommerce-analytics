-- Pedidos entregues cujo valor pago difere em mais de R$ 1 da soma de itens + frete.
-- A fonte tem algumas centenas desses casos (juros de parcelamento, vouchers);
-- o teste avisa quando passam de 1% dos pedidos entregues.
{{ config(severity='warn', warn_if='>0') }}

with divergent as (
    select count(*) as n
    from {{ ref('fct_orders') }}
    where is_delivered and abs(coalesce(payment_value, 0) - gross_value) > 1
),

total as (
    select count(*) as n from {{ ref('fct_orders') }} where is_delivered
)

select d.n as divergent_orders, t.n as delivered_orders
from divergent as d cross join total as t
where d.n > 0.01 * t.n
