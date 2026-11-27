// Aplicação Express.
// Abordagem design-first: o contrato docs/openapi/openapi.yaml valida cada pedido
// (express-openapi-validator) e gera a documentação interativa em /api-docs (Swagger UI).
const fs = require('fs');
const express = require('express');
const yaml = require('js-yaml');
const swaggerUi = require('swagger-ui-express');
const OpenApiValidator = require('express-openapi-validator');

const config = require('./config');
const routes = require('./routes');
const { naoEncontrado, tratarErros } = require('./middlewares/errors');

const contrato = yaml.load(fs.readFileSync(config.openapiPath, 'utf8'));

const app = express();

app.use(express.json());

// Documentação
app.get('/', (req, res) => res.redirect('/api-docs'));
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(contrato));
app.get('/openapi.json', (req, res) => res.json(contrato));

// Validação dos pedidos contra o contrato: tipos, campos obrigatórios, enums, formatos de data,
// parâmetros de query desconhecidos, etc. Um pedido inválido devolve 400 antes de chegar às rotas.
app.use(OpenApiValidator.middleware({
  apiSpec: JSON.parse(JSON.stringify(contrato)),
  validateRequests: true,
  validateResponses: false,
}));

// Recursos
app.use(routes);

// Erros
app.use(naoEncontrado);
app.use(tratarErros);

module.exports = app;
