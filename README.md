# Alojamento & Reservas

Projeto REST para gerir alojamentos locais, hóspedes, reservas e serviços extra.
Este repositório contém apenas a organização inicial e os artefactos de desenho:

- `database/` — modelo SQL, migrações e dados de demonstração;
- `backend/` — aplicação Node.js isolada da interface;
- `frontend/` — aplicação Web independente;
- `docs/openapi/` — especificação OpenAPI 3.0;
- `docs/er-model.md` — modelo entidade-relacionamento;
- `postman/` — coleção para consulta da API.

## Tecnologias previstas

- Node.js
- MySQL
- Docker Engine / Docker Compose
- OpenAPI 3.0
- Postman

## Base URI

```text
http://localhost:3000
```

## Execução inicial

Quando a implementação do servidor estiver concluída, a aplicação pode ser iniciada por:

```bash
docker compose up --build
```

## Organização do trabalho

| Responsável | Pasta de trabalho | Entregável |
| --- | --- | --- |
| Backend | `backend/` | API REST Node.js e integração MySQL |
| Frontend | `frontend/` | Aplicação Web |
| API/Docs | `docs/openapi/` e `postman/` | Contrato OpenAPI e collection |
| Base de dados | `database/` | Modelo ER, esquema e dados |
