"""Gera uma amostra pequena e consistente do dataset da Olist para o CI.

Sorteia uma fração dos pedidos e mantém todas as linhas relacionadas a eles
(clientes, itens, pagamentos, avaliações, produtos, vendedores e até 3
coordenadas por prefixo de CEP), preservando a integridade referencial.

Uso:
    python ingestion/make_sample.py --source data/olist --dest data/sample --frac 0.03
"""

from __future__ import annotations

import argparse
from pathlib import Path

import pandas as pd


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--source", type=Path, default=Path("data/olist"))
    parser.add_argument("--dest", type=Path, default=Path("data/sample"))
    parser.add_argument("--frac", type=float, default=0.03)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    def read(name: str) -> pd.DataFrame:
        return pd.read_csv(args.source / name, dtype=str, keep_default_na=False)

    orders = read("olist_orders_dataset.csv").sample(frac=args.frac, random_state=args.seed)
    ids = set(orders["order_id"])

    items = read("olist_order_items_dataset.csv").query("order_id in @ids")
    payments = read("olist_order_payments_dataset.csv").query("order_id in @ids")
    reviews = read("olist_order_reviews_dataset.csv").query("order_id in @ids")
    customers = read("olist_customers_dataset.csv").query("customer_id in @orders.customer_id")
    products = read("olist_products_dataset.csv").query("product_id in @items.product_id")
    sellers = read("olist_sellers_dataset.csv").query("seller_id in @items.seller_id")

    zips = set(customers["customer_zip_code_prefix"]) | set(sellers["seller_zip_code_prefix"])
    geo = (read("olist_geolocation_dataset.csv")
           .query("geolocation_zip_code_prefix in @zips")
           .groupby("geolocation_zip_code_prefix").head(3))

    out = {
        "olist_orders_dataset.csv": orders,
        "olist_order_items_dataset.csv": items,
        "olist_order_payments_dataset.csv": payments,
        "olist_order_reviews_dataset.csv": reviews,
        "olist_customers_dataset.csv": customers,
        "olist_products_dataset.csv": products,
        "olist_sellers_dataset.csv": sellers,
        "olist_geolocation_dataset.csv": geo,
        "product_category_name_translation.csv": read("product_category_name_translation.csv"),
    }
    args.dest.mkdir(parents=True, exist_ok=True)
    for name, df in out.items():
        df.to_csv(args.dest / name, index=False)
        print(f"{name:42s} {len(df):>7,} linhas")


if __name__ == "__main__":
    main()
