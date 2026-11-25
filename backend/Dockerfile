# Imagem do MySQL com a base de dados alojamento_local já carregada.
# Os scripts em /docker-entrypoint-initdb.d/ correm automaticamente no primeiro arranque
# (quando o volume de dados ainda está vazio).
FROM mysql:8.4

ENV MYSQL_DATABASE=alojamento_local

COPY alojamento_local.sql /docker-entrypoint-initdb.d/01-alojamento_local.sql
