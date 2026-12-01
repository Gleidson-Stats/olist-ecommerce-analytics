# Conexão com o PostgreSQL onde o dbt materializou os marts.
# Usa as mesmas variáveis de ambiente do restante do projeto.
conectar <- function() {
  DBI::dbConnect(
    RPostgreSQL::PostgreSQL(),
    host     = Sys.getenv("PGHOST", "localhost"),
    port     = as.integer(Sys.getenv("PGPORT", "5432")),
    user     = Sys.getenv("PGUSER", "olist"),
    password = Sys.getenv("PGPASSWORD", "olist"),
    dbname   = Sys.getenv("PGDATABASE", "olist")
  )
}

consultar <- function(con, sql) DBI::dbGetQuery(con, sql)
