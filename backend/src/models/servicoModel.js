// Acesso à tabela servico (serviços extra).
const { query } = require('../config/db');

const COLS = 'id, nome, descricao, preco, tipo_preco AS tipoPreco';

const listar = ({ precoMax, tipoPreco } = {}) => {
  const condicoes = [];
  const valores = [];
  if (precoMax !== undefined && precoMax !== null && precoMax !== '') {
    condicoes.push('preco <= ?'); valores.push(Number(precoMax));
  }
  if (tipoPreco) { condicoes.push('tipo_preco = ?'); valores.push(tipoPreco); }
  const where = condicoes.length ? `WHERE ${condicoes.join(' AND ')}` : '';
  return query(`SELECT ${COLS} FROM servico ${where} ORDER BY id`, valores);
};

const obter = async (id) => (await query(`SELECT ${COLS} FROM servico WHERE id = ?`, [id]))[0];

const criar = async (s) => {
  const res = await query(
    'INSERT INTO servico (nome, descricao, preco, tipo_preco) VALUES (?, ?, ?, ?)',
    [s.nome, s.descricao ?? null, s.preco, s.tipoPreco],
  );
  return res.insertId;
};

const atualizar = (id, s) => query(
  'UPDATE servico SET nome = ?, descricao = ?, preco = ?, tipo_preco = ? WHERE id = ?',
  [s.nome, s.descricao ?? null, s.preco, s.tipoPreco, id],
);

const apagar = async (id) => (await query('DELETE FROM servico WHERE id = ?', [id])).affectedRows;

module.exports = {
  listar, obter, criar, atualizar, apagar,
};
