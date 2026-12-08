
//docker-compose.yml liga a API ao container do MySQL.
const path = require('path');

module.exports = {
  port: Number(process.env.PORT || 8080),

  // valida os pedidos e gera a documentação em /api-docs
  openapiPath: process.env.OPENAPI_PATH
    || path.join(__dirname, '..', '..', '..', 'docs', 'openapi', 'openapi.yaml'),

  db: {
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '12345678',
    database: process.env.DB_NAME || 'alojamento_local',
  },
};
