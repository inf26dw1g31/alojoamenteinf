// Regras de negócio dos serviços extra.
const servicos = require('../models/servicoModel');
const reservas = require('../models/reservaModel');
const { HttpError } = require('../middlewares/errors');

const obterOuFalhar = async (id) => {
  const s = await servicos.obter(id);
  if (!s) throw new HttpError(404, 'Serviço não encontrado.');
  return s;
};

const listar = (filtros) => servicos.listar(filtros);

const obter = (id) => obterOuFalhar(id);

const criar = async (dados) => servicos.obter(await servicos.criar(dados));

// As reservas já feitas mantêm o preço com que o serviço foi acrescentado (preco_unitario)
const atualizar = async (id, dados) => {
  await obterOuFalhar(id);
  await servicos.atualizar(id, dados);
  return servicos.obter(id);
};

// Um serviço usado em reservas não pode ser apagado (a chave estrangeira devolve 409)
const apagar = async (id) => {
  if (!(await servicos.apagar(id))) throw new HttpError(404, 'Serviço não encontrado.');
};

// Relação m:n: reservas que incluem o serviço
const listarReservas = async (id) => {
  await obterOuFalhar(id);
  return reservas.listarPorServico(id);
};

module.exports = {
  listar, obter, criar, atualizar, apagar, listarReservas, obterOuFalhar,
};
