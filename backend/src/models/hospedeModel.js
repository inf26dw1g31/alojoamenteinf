// Acesso à tabela hospede.
const { query } = require('../config/db');

const COLS = 'id, nome, email, telefone, nacionalidade, documento';

const listar = ({ nome, nacionalidade } = {}) => {
  const condicoes = [];
  const valores = [];
  if (nome) { condicoes.push('nome LIKE ?'); valores.push(`%${nome}%`); }
  if (nacionalidade) { condicoes.push('nacionalidade = ?'); valores.push(nacionalidade); }
  const where = condicoes.length ? `WHERE ${condicoes.join(' AND ')}` : '';
  return query(`SELECT ${COLS} FROM hospede ${where} ORDER BY id`, valores);
};

const obter = async (id) => (await query(`SELECT ${COLS} FROM hospede WHERE id = ?`, [id]))[0];

const criar = async (h) => {
  const res = await query(
    'INSERT INTO hospede (nome, email, telefone, nacionalidade, documento) VALUES (?, ?, ?, ?, ?)',
    [h.nome, h.email, h.telefone ?? null, h.nacionalidade, h.documento ?? null],
  );
  return res.insertId;
};

const atualizar = (id, h) => query(
  'UPDATE hospede SET nome = ?, email = ?, telefone = ?, nacionalidade = ?, documento = ? WHERE id = ?',
  [h.nome, h.email, h.telefone ?? null, h.nacionalidade, h.documento ?? null, id],
);

const apagar = async (id) => (await query('DELETE FROM hospede WHERE id = ?', [id])).affectedRows;

module.exports = {
  listar, obter, criar, atualizar, apagar,
};
