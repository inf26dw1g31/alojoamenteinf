// Acesso à tabela alojamento. As colunas são convertidas para os nomes da API (camelCase).
const { query } = require('../config/db');

const COLS = 'id, nome, tipo, localidade, morada, capacidade, preco_noite AS precoNoite, descricao';

const listar = ({ localidade, tipo, capacidadeMin } = {}) => {
  const condicoes = [];
  const valores = [];
  if (localidade) { condicoes.push('localidade = ?'); valores.push(localidade); }
  if (tipo) { condicoes.push('tipo = ?'); valores.push(tipo); }
  if (capacidadeMin) { condicoes.push('capacidade >= ?'); valores.push(Number(capacidadeMin)); }
  const where = condicoes.length ? `WHERE ${condicoes.join(' AND ')}` : '';
  return query(`SELECT ${COLS} FROM alojamento ${where} ORDER BY id`, valores);
};

const obter = async (id) => (await query(`SELECT ${COLS} FROM alojamento WHERE id = ?`, [id]))[0];

const criar = async (a) => {
  const res = await query(
    `INSERT INTO alojamento (nome, tipo, localidade, morada, capacidade, preco_noite, descricao)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [a.nome, a.tipo, a.localidade, a.morada ?? null, a.capacidade, a.precoNoite, a.descricao ?? null],
  );
  return res.insertId;
};

const atualizar = (id, a) => query(
  `UPDATE alojamento SET nome = ?, tipo = ?, localidade = ?, morada = ?, capacidade = ?,
     preco_noite = ?, descricao = ?
   WHERE id = ?`,
  [a.nome, a.tipo, a.localidade, a.morada ?? null, a.capacidade, a.precoNoite, a.descricao ?? null, id],
);

const apagar = async (id) => (await query('DELETE FROM alojamento WHERE id = ?', [id])).affectedRows;

module.exports = {
  listar, obter, criar, atualizar, apagar,
};
