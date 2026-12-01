# Atalhos do projeto. Requer Docker, Python 3.11+ e as dependências de requirements.txt.
export PGHOST ?= localhost
export PGPORT ?= 5432
export PGUSER ?= olist
export PGPASSWORD ?= olist
export PGDATABASE ?= olist
export DBT_PROFILES_DIR := $(CURDIR)/dbt

SOURCE ?= data/olist

.PHONY: up down ingest build docs all sample

up:        ## Sobe o PostgreSQL
	docker compose up -d --wait

down:      ## Derruba o PostgreSQL
	docker compose down

ingest:    ## Carrega os CSVs no schema raw (SOURCE=data/sample para a amostra)
	python ingestion/load_raw.py --source $(SOURCE)

build:     ## Roda modelos e testes do dbt
	cd dbt && dbt build

docs:      ## Gera e abre a documentação do dbt
	cd dbt && dbt docs generate && dbt docs serve

all: up ingest build

sample:    ## Regera a amostra usada no CI
	python ingestion/make_sample.py --source data/olist --dest data/sample
