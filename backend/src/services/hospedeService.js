// Regras de negócio dos hóspedes.
const hospedes = require('../models/hospedeModel');
const reservas = require('../models/reservaModel');
const { HttpError } = require('../middlewares/errors');

const obterOuFalhar = async (id) => {
  const h = await hospedes.obter(id);
  if (!h) throw new HttpError(404, 'Hóspede não encontrado.');
  return h;
};

const listar = (filtros) => hospedes.listar(filtros);

const obter = (id) => obterOuFalhar(id);

// O email é único: um email repetido devolve 409 (ER_DUP_ENTRY)
const criar = async (dados) => hospedes.obter(await hospedes.criar(dados));

const atualizar = async (id, dados) => {
  await obterOuFalhar(id);
  await hospedes.atualizar(id, dados);
  return hospedes.obter(id);
};

// Um hóspede com reservas não pode ser apagado (a chave estrangeira devolve 409)
const apagar = async (id) => {
  if (!(await hospedes.apagar(id))) throw new HttpError(404, 'Hóspede não encontrado.');
};

// Relação 1:n: reservas do hóspede
const listarReservas = async (id) => {
  await obterOuFalhar(id);
  return reservas.listarPorHospede(id);
};

module.exports = {
  listar, obter, criar, atualizar, apagar, listarReservas,
};
