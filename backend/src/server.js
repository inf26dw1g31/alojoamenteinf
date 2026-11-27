// Ponto de entrada: arranca o servidor HTTP.
const app = require('./app');
const config = require('./config');
const { verificarLigacao } = require('./config/db');

app.listen(config.port, () => {
  console.log(`API a correr em http://localhost:${config.port}`);
  console.log(`Documentação em http://localhost:${config.port}/api-docs`);
  verificarLigacao();
});
