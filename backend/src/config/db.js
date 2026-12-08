// Ligação ao MySQL
const mysql = require('mysql2');
const config = require('./index');

const pool = mysql.createPool({
  ...config.db,
  charset: 'utf8mb4',
  waitForConnections: true,
  connectionLimit: 10,
  dateStrings: true, // DATE volta como texto 'YYYY-MM-DD'
  decimalNumbers: true, // DECIMAL volta como número
}).promise();


// - num SELECT, a lista de linhas;
// - num INSERT/UPDATE/DELETE, um objeto com insertId e affectedRows.
const query = async (sql, params = []) => {
  const [result] = await pool.query(sql, params);
  return result;
};

// Confirma a ligação no arranque.
const verificarLigacao = () => pool.query('SELECT 1')
  .then(() => console.log('Ligação à base de dados ativa.'))
  .catch((err) => console.log(`Erro na ligação à base de dados: ${err.message}`));

module.exports = { query, verificarLigacao };
