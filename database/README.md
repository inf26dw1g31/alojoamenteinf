# Base de dados

- `schema.sql`: cria o schema `alojamento_local`, as 5 tabelas, as chaves estrangeiras e as restrições, e insere **30 registos em cada tabela** (dados fictícios);
- `Dockerfile`: imagem `mysql:8.4` que corre o `schema.sql` no primeiro arranque.

O SGBD utilizado é MySQL 8.4. O modelo entidade-relacionamento está em [`docs/er-model.md`](../docs/er-model.md).

## Carregar sem Docker

```bash
mysql -u root -p --default-character-set=utf8mb4 < database/schema.sql
```

O script apaga e volta a criar o schema `alojamento_local`, por isso repõe sempre os dados iniciais.

## Com Docker

O `docker-compose.yml` usa a imagem publicada no Docker Hub. Para construir a imagem localmente e arrancar a aplicação:

```bash
docker compose -f docker-compose.yml -f docker-compose.build.yml up --build
```

O script só corre quando o volume de dados está vazio; para o voltar a correr com a imagem publicada:

```bash
docker compose down -v
docker compose up -d
```
