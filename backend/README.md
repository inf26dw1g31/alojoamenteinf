# Backend

API REST em Node.js (Express) com MySQL (mysql2).

A abordagem é *design-first*: o contrato [`docs/openapi/openapi.yaml`](../docs/openapi/openapi.yaml) é carregado no arranque e serve para

- **validar cada pedido** (`express-openapi-validator`): tipos, campos obrigatórios, enums, datas, parâmetros desconhecidos. Um pedido inválido devolve 400 antes de chegar às rotas;
- **gerar a documentação interativa** em `/api-docs` (Swagger UI).

## Estrutura

```
src/
├── server.js          Arranque do servidor HTTP
├── app.js             Express, Swagger UI, validação OpenAPI, rotas e erros
├── config/
│   ├── index.js       Porta, caminho do openapi.yaml e dados de ligação (variáveis de ambiente)
│   └── db.js          Pool de ligações ao MySQL
├── routes/            Definição das rotas de cada recurso
├── controllers/       Pedido HTTP → serviço → resposta (código + JSON)
├── services/          Regras de negócio (validação das reservas, cálculo do valor total)
├── models/            Acesso a dados (SQL); converte snake_case ↔ camelCase
└── middlewares/
    └── errors.js      Erros HTTP e conversão dos erros do MySQL e do validador
```

## Executar sem Docker

Requisitos: Node.js 18 ou superior e um MySQL com o `database/schema.sql` carregado.

```bash
cd backend
npm install
npm start
```

A API fica em http://localhost:8080 e a documentação em http://localhost:8080/api-docs.

## Variáveis de ambiente

| Variável | Por omissão |
| --- | --- |
| `PORT` | `8080` |
| `DB_HOST` | `localhost` |
| `DB_PORT` | `3306` |
| `DB_USER` | `root` |
| `DB_PASSWORD` | `12345678` |
| `DB_NAME` | `alojamento_local` |
| `OPENAPI_PATH` | `../docs/openapi/openapi.yaml` |
