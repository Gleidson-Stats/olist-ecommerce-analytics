"""Carrega os CSVs do Brazilian E-Commerce Public Dataset by Olist no PostgreSQL.

Cada arquivo vira uma tabela no schema ``raw``, com todas as colunas como texto,
exatamente como vieram da fonte. A tipagem e a limpeza ficam a cargo do dbt
(camada de staging), seguindo o padrão ELT.

Uso:
    python ingestion/load_raw.py --source data/olist
    python ingestion/load_raw.py --source data/sample   # amostra usada no CI

A conexão é lida das variáveis de ambiente PGHOST, PGPORT, PGUSER, PGPASSWORD
e PGDATABASE (padrão: localhost:5432, usuário/senha/banco "olist").
"""

from __future__ import annotations

import argparse
import csv
import logging
import os
import sys
import time
from pathlib import Path

import psycopg
from psycopg import sql

# Arquivo de origem -> nome da tabela no schema raw
TABLES: dict[str, str] = {
    "olist_customers_dataset.csv": "customers",
    "olist_geolocation_dataset.csv": "geolocation",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_orders_dataset.csv": "orders",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv": "product_category_name_translation",
}

SCHEMA = "raw"

log = logging.getLogger("load_raw")


def connection_string() -> str:
    env = os.environ.get
    return (
        f"host={env('PGHOST', 'localhost')} port={env('PGPORT', '5432')} "
        f"user={env('PGUSER', 'olist')} password={env('PGPASSWORD', 'olist')} "
        f"dbname={env('PGDATABASE', 'olist')}"
    )


def read_header(path: Path) -> list[str]:
    with path.open(encoding="utf-8-sig", newline="") as f:
        header = next(csv.reader(f))
    return [col.strip().lower() for col in header]


def load_table(conn: psycopg.Connection, path: Path, table: str) -> int:
    """Recria a tabela e carrega o CSV com COPY. Retorna o número de linhas."""
    columns = read_header(path)
    ident = sql.Identifier(SCHEMA, table)

    with conn.cursor() as cur:
        cur.execute(sql.SQL("DROP TABLE IF EXISTS {}").format(ident))
        cur.execute(
            sql.SQL("CREATE TABLE {} ({}, _loaded_at timestamptz NOT NULL DEFAULT now())").format(
                ident,
                sql.SQL(", ").join(
                    sql.SQL("{} text").format(sql.Identifier(c)) for c in columns
                ),
            )
        )
        copy_stmt = sql.SQL("COPY {} ({}) FROM STDIN WITH (FORMAT csv, HEADER true)").format(
            ident, sql.SQL(", ").join(sql.Identifier(c) for c in columns)
        )
        with path.open("rb") as f, cur.copy(copy_stmt) as copy:
            while chunk := f.read(1 << 20):
                copy.write(chunk)
        cur.execute(sql.SQL("SELECT count(*) FROM {}").format(ident))
        return cur.fetchone()[0]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--source", type=Path, default=Path("data/olist"),
                        help="pasta com os CSVs da Olist")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")

    missing = [name for name in TABLES if not (args.source / name).exists()]
    if missing:
        log.error("Arquivos ausentes em %s: %s", args.source, ", ".join(missing))
        log.error("Baixe o dataset em https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce")
        return 1

    with psycopg.connect(connection_string()) as conn:
        conn.execute(sql.SQL("CREATE SCHEMA IF NOT EXISTS {}").format(sql.Identifier(SCHEMA)))
        for filename, table in TABLES.items():
            start = time.perf_counter()
            rows = load_table(conn, args.source / filename, table)
            log.info("%-36s %10s linhas  (%.1fs)", f"{SCHEMA}.{table}", f"{rows:,}",
                     time.perf_counter() - start)
    return 0


if __name__ == "__main__":
    sys.exit(main())
