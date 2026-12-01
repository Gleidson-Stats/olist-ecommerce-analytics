# Pipeline de dados e analytics de e-commerce (Olist)

[![CI](https://github.com/Gleidson-Stats/olist-ecommerce-analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/Gleidson-Stats/olist-ecommerce-analytics/actions/workflows/ci.yml)
[![Relatório](https://img.shields.io/badge/relat%C3%B3rio-online-1F4E79)](https://gleidson-stats.github.io/olist-ecommerce-analytics/)
[![Documentação dbt](https://img.shields.io/badge/docs-dbt-FF694B?logo=dbt&logoColor=white)](https://gleidson-stats.github.io/olist-ecommerce-analytics/dbt/)
![R](https://img.shields.io/badge/R-276DC3?logo=r&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)

Projeto de ponta a ponta sobre ~100 mil pedidos reais do maior marketplace brasileiro de
lojas pequenas: **ingestão em Python → PostgreSQL → modelagem e testes com dbt →
análise estatística em R e Quarto**, com integração contínua e publicação automática.

> **Por que isso importa para uma pequena empresa:** a maioria dos negócios tem os
> dados espalhados em planilhas, ERP e plataforma de vendas. Este projeto mostra como
> transformar isso em **tabelas confiáveis e testadas**, prontas para responder
> perguntas como *"quais clientes estou perdendo?"* e *"o atraso na entrega está
> derrubando minhas avaliações?"*.

📊 **[Relatório da análise](https://gleidson-stats.github.io/olist-ecommerce-analytics/)** ·
📚 **[Documentação dos modelos e linhagem dos dados](https://gleidson-stats.github.io/olist-ecommerce-analytics/dbt/)**

## Arquitetura

```mermaid
flowchart LR
    A[9 arquivos CSV<br/>Olist / Kaggle] -->|Python + COPY| B[(PostgreSQL<br/>schema raw)]
    B --> C[staging<br/>tipagem e limpeza]
    C --> D[intermediate<br/>agregações por pedido]
    D --> E[marts<br/>fatos e dimensões]
    E --> F[RFM]
    E --> G[Retenção por coorte]
    E --> H[Desempenho de entrega]
    F & G & H --> I[Relatório em R + Quarto]
```

| Camada | Modelos | O que faz |
|---|---|---|
| `raw` | 9 tabelas | Dados exatamente como vieram da fonte, todos como texto |
| `staging` | 8 views | Tipagem, padronização de nomes, correção de erros da fonte e geolocalização deduplicada |
| `intermediate` | 3 views | Itens, pagamentos e avaliações agregados por pedido |
| `marts` | 8 tabelas | `fct_orders`, `fct_order_items`, `dim_customers`, `dim_products`, `dim_sellers`, `mart_customer_rfm`, `mart_cohort_retention`, `mart_delivery_performance` |

**58 testes de dados** garantem a qualidade a cada execução: unicidade e não nulidade de
chaves, integridade referencial, valores aceitos, faixas válidas (notas de 1 a 5, preços
não negativos, taxas entre 0 e 1) e regras de negócio (entrega depois da compra,
pagamento coerente com o valor do pedido).

## Principais resultados

| Achado | Número |
|---|---|
| Avaliações negativas (nota 1 ou 2) quando o pedido chega **no prazo** | **9,5%** |
| Avaliações negativas com **4 a 7 dias** de atraso | **62%** |
| Aumento da chance de avaliação negativa com 8 a 14 dias de atraso (regressão logística, com controles) | **40 vezes** |
| Avaliações negativas que seriam evitadas sem atrasos | **~3.500 (28% do total)** |
| Chance de atraso em fev–mar/2018 em relação aos demais meses | **4,3 vezes** |
| Clientes que voltam a comprar em até 1 ano (Kaplan-Meier) | **3,0%** |
| Recompra em 1 ano quando a primeira entrega atrasou | **2,4%** (log-rank, p = 0,005) |
| Clientes "em risco de alto valor" | **13,8 mil**, ticket médio de R$ 294 |

**Conclusão:** o atraso é o principal motor da insatisfação, e ele é em boa parte uma
**promessa de prazo mal calibrada** na alta temporada e nas rotas longas. Com recompra
tão baixa, cada primeira entrega é decisiva. O relatório traz as recomendações e a
metodologia completa.

### Métodos estatísticos

- Proporções com intervalos de confiança exatos (binomiais)
- Regressão logística para avaliação negativa e para atraso, com razões de chances e IC de 95%
- Estimativa contrafactual de avaliações negativas evitáveis
- Segmentação RFM por quintis
- Retenção por coorte e análise de sobrevivência (Kaplan-Meier e teste log-rank)
- Distância vendedor–cliente pela fórmula de Haversine

## Qualidade dos dados: o que foi encontrado e tratado

| Problema na fonte | Tratamento |
|---|---|
| O mesmo comprador recebe um `customer_id` diferente a cada pedido | As análises de cliente usam `customer_unique_id` (96.096 pessoas para 99.441 pedidos) |
| 555 pedidos com mais de uma avaliação, e `review_id` repetido entre pedidos | Chave composta `(review_id, order_id)` e uso da avaliação mais recente |
| ~1 milhão de linhas de geolocalização para 19 mil prefixos de CEP | Uma linha por prefixo, com a mediana das coordenadas |
| 2 categorias sem tradução e 610 produtos sem categoria | Categoria original como alternativa e `unknown` para os ausentes |
| Colunas com erro de digitação (`product_name_lenght`) | Renomeadas no staging |
| 2 pagamentos com 0 parcelas | Tratados como pagamento à vista |
| 8 pedidos "entregues" sem data de entrega | Excluídos das métricas de prazo (`is_delivered`) |
| 247 pedidos entregues com pagamento diferente de itens + frete (> R$ 1) | Monitorado por teste com alerta acima de 1% |
| Meses das pontas com poucos pedidos (set/2016 a dez/2016 e set/2018 em diante) | Análises restritas a jan/2017 a ago/2018 (variáveis do dbt) |

## Como executar

Requisitos: Docker, Python 3.11+ e `make`.

```bash
git clone https://github.com/Gleidson-Stats/olist-ecommerce-analytics
cd olist-ecommerce-analytics
pip install -r requirements.txt
```

Baixe o [dataset no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
e descompacte os CSVs em `data/olist/`. Depois:

```bash
make all
```

Esse comando sobe o PostgreSQL, carrega os dados e roda modelos e testes. Para testar
rápido com a amostra incluída no repositório (3% dos pedidos), use:

```bash
make up ingest build SOURCE=data/sample
```

Para navegar pela documentação e pelo grafo de linhagem localmente: `make docs`.
Para gerar o relatório (requer R e os pacotes listados nele): `quarto render analysis`.
Os resultados ficam congelados em `analysis/_freeze/`, e o CI publica o relatório sem
precisar dos dados completos.

## Estrutura

```
ingestion/
  load_raw.py         # carga dos CSVs no PostgreSQL (COPY, schema raw)
  make_sample.py      # gera a amostra consistente usada no CI
dbt/
  models/staging/     # 8 modelos + fontes e testes
  models/intermediate/
  models/marts/       # fatos, dimensões e marts analíticos
  tests/              # testes de regra de negócio e teste genérico accepted_range
data/sample/          # amostra de 3% para o CI
analysis/             # relatório estatístico em R + Quarto
.github/workflows/    # CI: ingestão + dbt build + publicação do relatório e da documentação
```

## Dados

*Brazilian E-Commerce Public Dataset by Olist*, disponível no
[Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) sob licença
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Pedidos de
set/2016 a out/2018.

---

**Gleidson Soares · [G Soares Analytics](https://gleidson-stats.github.io)**: estatística
e engenharia de dados para pesquisadores e pequenas empresas.
