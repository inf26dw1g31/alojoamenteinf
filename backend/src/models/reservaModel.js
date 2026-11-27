// Acesso à tabela reserva e à tabela de ligação reserva_servico (relação m:n).
const { query } = require('../config/db');

const COLS = 'r.id, r.alojamento_id AS alojamentoId, r.hospede_id AS hospedeId, '
  + 'r.checkin, r.checkout, r.num_hospedes AS numHospedes, r.estado, r.valor_total AS valorTotal';

const SERVICO_COLS = 'rs.servico_id AS servicoId, s.nome, s.tipo_preco AS tipoPreco, '
  + 'rs.quantidade, rs.preco_unitario AS precoUnitario';

// ---------- reserva ----------

const listar = ({
  checkin, checkout, estado, alojamento, hospede,
} = {}) => {
  const condicoes = [];
  const valores = [];
  if (checkin) { condicoes.push('r.checkin >= ?'); valores.push(checkin); }
  if (checkout) { condicoes.push('r.checkout <= ?'); valores.push(checkout); }
  if (estado) { condicoes.push('r.estado = ?'); valores.push(estado); }
  if (alojamento) { condicoes.push('r.alojamento_id = ?'); valores.push(Number(alojamento)); }
  if (hospede) { condicoes.push('r.hospede_id = ?'); valores.push(Number(hospede)); }
  const where = condicoes.length ? `WHERE ${condicoes.join(' AND ')}` : '';
  return query(`SELECT ${COLS} FROM reserva r ${where} ORDER BY r.checkin, r.id`, valores);
};

// Relação 1:n com alojamento e com hóspede
const listarPorAlojamento = (id) => query(
  `SELECT ${COLS} FROM reserva r WHERE r.alojamento_id = ? ORDER BY r.checkin`,
  [id],
);
const listarPorHospede = (id) => query(
  `SELECT ${COLS} FROM reserva r WHERE r.hospede_id = ? ORDER BY r.checkin`,
  [id],
);

// Relação m:n vista do lado do serviço
const listarPorServico = (id) => query(
  `SELECT ${COLS}
   FROM reserva r JOIN reserva_servico rs ON rs.reserva_id = r.id
   WHERE rs.servico_id = ?
   ORDER BY r.checkin`,
  [id],
);

const obter = async (id) => (await query(`SELECT ${COLS} FROM reserva r WHERE r.id = ?`, [id]))[0];

const criar = async (r) => {
  const res = await query(
    `INSERT INTO reserva (alojamento_id, hospede_id, checkin, checkout, num_hospedes, estado)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [r.alojamentoId, r.hospedeId, r.checkin, r.checkout, r.numHospedes, r.estado || 'pendente'],
  );
  return res.insertId;
};

const atualizar = (id, r) => query(
  `UPDATE reserva SET alojamento_id = ?, hospede_id = ?, checkin = ?, checkout = ?,
     num_hospedes = ?, estado = ?
   WHERE id = ?`,
  [r.alojamentoId, r.hospedeId, r.checkin, r.checkout, r.numHospedes, r.estado || 'pendente', id],
);

const apagar = async (id) => (await query('DELETE FROM reserva WHERE id = ?', [id])).affectedRows;

// Reservas ativas do mesmo alojamento cujas datas se cruzam com [checkin, checkout[
const sobrepostas = (alojamentoId, checkin, checkout, ignorarId = 0) => query(
  `SELECT id FROM reserva
   WHERE alojamento_id = ? AND estado <> 'cancelada' AND id <> ?
     AND checkin < ? AND checkout > ?`,
  [alojamentoId, ignorarId, checkout, checkin],
);

// Dados necessários para calcular o valor total
const dadosParaCalculo = async (id) => (await query(
  `SELECT r.checkin, r.checkout, r.num_hospedes AS numHospedes, a.preco_noite AS precoNoite
   FROM reserva r JOIN alojamento a ON a.id = r.alojamento_id
   WHERE r.id = ?`,
  [id],
))[0];

const atualizarValor = (id, valor) => query('UPDATE reserva SET valor_total = ? WHERE id = ?', [valor, id]);

// ---------- reserva_servico (m:n) ----------

const listarServicos = (reservaId) => query(
  `SELECT ${SERVICO_COLS}
   FROM reserva_servico rs JOIN servico s ON s.id = rs.servico_id
   WHERE rs.reserva_id = ?
   ORDER BY s.nome`,
  [reservaId],
);

const obterServico = async (reservaId, servicoId) => (await query(
  `SELECT ${SERVICO_COLS}
   FROM reserva_servico rs JOIN servico s ON s.id = rs.servico_id
   WHERE rs.reserva_id = ? AND rs.servico_id = ?`,
  [reservaId, servicoId],
))[0];

const adicionarServico = (reservaId, servicoId, quantidade, precoUnitario) => query(
  'INSERT INTO reserva_servico (reserva_id, servico_id, quantidade, preco_unitario) VALUES (?, ?, ?, ?)',
  [reservaId, servicoId, quantidade, precoUnitario],
);

const removerServico = async (reservaId, servicoId) => (await query(
  'DELETE FROM reserva_servico WHERE reserva_id = ? AND servico_id = ?',
  [reservaId, servicoId],
)).affectedRows;

module.exports = {
  listar,
  listarPorAlojamento,
  listarPorHospede,
  listarPorServico,
  obter,
  criar,
  atualizar,
  apagar,
  sobrepostas,
  dadosParaCalculo,
  atualizarValor,
  listarServicos,
  obterServico,
  adicionarServico,
  removerServico,
};
