// Regras de negócio dos alojamentos.
const alojamentos = require('../models/alojamentoModel');
const reservas = require('../models/reservaModel');
const { HttpError } = require('../middlewares/errors');

const obterOuFalhar = async (id) => {
  const a = await alojamentos.obter(id);
  if (!a) throw new HttpError(404, 'Alojamento não encontrado.');
  return a;
};

const listar = (filtros) => alojamentos.listar(filtros);

const obter = (id) => obterOuFalhar(id);

const criar = async (dados) => alojamentos.obter(await alojamentos.criar(dados));

const atualizar = async (id, dados) => {
  await obterOuFalhar(id);
  await alojamentos.atualizar(id, dados);
  return alojamentos.obter(id);
};

// Um alojamento com reservas não pode ser apagado (a chave estrangeira devolve 409)
const apagar = async (id) => {
  if (!(await alojamentos.apagar(id))) throw new HttpError(404, 'Alojamento não encontrado.');
};

// Relação 1:n: reservas do alojamento
const listarReservas = async (id) => {
  await obterOuFalhar(id);
  return reservas.listarPorAlojamento(id);
};

module.exports = {
  listar, obter, criar, atualizar, apagar, listarReservas,
};
