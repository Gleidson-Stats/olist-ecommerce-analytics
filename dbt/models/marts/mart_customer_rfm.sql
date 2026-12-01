-- Segmentação RFM (recência, frequência e valor) dos clientes com pedidos entregues
-- no período de análise. Data de referência: fim do período (var analysis_end).
{% set ref_date = "'" ~ var('analysis_end') ~ "'::date" %}

with base as (
    select
        customer_unique_id,
        {{ ref_date }} - max(purchased_at)::date    as recency_days,
        count(*)                                    as frequency,
        sum(gross_value)                            as monetary
    from {{ ref('fct_orders') }}
    where is_delivered
      and purchased_at >= '{{ var("analysis_start") }}'
      and purchased_at <  '{{ var("analysis_end") }}'
    group by 1
),

scored as (
    select
        *,
        -- Quintis: 5 = melhor. Recência menor é melhor.
        6 - ntile(5) over (order by recency_days)   as r_score,
        ntile(5) over (order by monetary)           as m_score,
        -- Mais de 95% dos clientes compram uma única vez, então a frequência
        -- usa faixas fixas em vez de quintis.
        case when frequency >= 3 then 3 when frequency = 2 then 2 else 1 end as f_score
    from base
)

select
    *,
    case
        when f_score >= 2 and r_score >= 4                 then 'Campeões'
        when f_score >= 2                                  then 'Recorrentes'
        when r_score >= 4 and m_score >= 4                 then 'Novos de alto valor'
        when r_score >= 4                                  then 'Novos'
        when r_score between 2 and 3 and m_score >= 4      then 'Em risco de alto valor'
        when r_score between 2 and 3                       then 'Em risco'
        else 'Inativos'
    end as segment
from scored
