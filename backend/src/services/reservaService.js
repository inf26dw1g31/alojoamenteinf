// Regras de negócio das reservas e da relação m:n com os serviços extra.
const reservas = require('../models/reservaModel');
const alojamentos = require('../models/alojamentoModel');
const hospedes = require('../models/hospedeModel');
const servicos = require('../models/servicoModel');
const { HttpError } = require('../middlewares/errors');

const noites = (checkin, checkout) => Math.round((Date.parse(checkout) - Date.parse(checkin)) / 864e5);

const obterOuFalhar = async (id) => {
  const r = await reservas.obter(id);
  if (!r) throw new HttpError(404, 'Reserva não encontrada.');
  return r;
};

// Verifica os dados antes de gravar. idAtual: no PUT, para a reserva não chocar consigo própria.
const validar = async (dados, idAtual = 0) => {
  if (noites(dados.checkin, dados.checkout) < 1) {
    throw new HttpError(400, 'A data de checkout tem de ser posterior à data de checkin.');
  }
  const alojamento = await alojamentos.obter(dados.alojamentoId);
  if (!alojamento) throw new HttpError(404, 'O alojamento indicado não existe.');
  if (dados.numHospedes > alojamento.capacidade) {
    throw new HttpError(400, `O alojamento só tem capacidade para ${alojamento.capacidade} hóspedes.`);
  }
  if (!(await hospedes.obter(dados.hospedeId))) throw new HttpError(404, 'O hóspede indicado não existe.');

  if ((dados.estado || 'pendente') !== 'cancelada') {
    const conflito = await reservas.sobrepostas(dados.alojamentoId, dados.checkin, dados.checkout, idAtual);
    if (conflito.length > 0) {
      throw new HttpError(409, `As datas sobrepõem-se à reserva ${conflito[0].id} do mesmo alojamento.`);
    }
  }
};

// valorTotal = noites x preço por noite + serviços extra
//   por_noite:   preço x quantidade x noites
//   por_pessoa:  preço x quantidade x hóspedes
//   por_reserva: preço x quantidade
const recalcularValor = async (id) => {
  const r = await reservas.dadosParaCalculo(id);
  if (!r) return;
  const n = noites(r.checkin, r.checkout);
  let total = n * Number(r.precoNoite);
  (await reservas.listarServicos(id)).forEach((s) => {
    const base = Number(s.precoUnitario) * s.quantidade;
    if (s.tipoPreco === 'por_noite') total += base * n;
    else if (s.tipoPreco === 'por_pessoa') total += base * r.numHospedes;
    else total += base;
  });
  await reservas.atualizarValor(id, Math.round(total * 100) / 100);
};

// ---------- CRUD ----------

const listar = (filtros) => reservas.listar(filtros);

const obter = (id) => obterOuFalhar(id);

const criar = async (dados) => {
  await validar(dados);
  const id = await reservas.criar(dados);
  await recalcularValor(id);
  return reservas.obter(id);
};

const atualizar = async (id, dados) => {
  await obterOuFalhar(id);
  await validar(dados, id);
  await reservas.atualizar(id, dados);
  await recalcularValor(id);
  return reservas.obter(id);
};

// Os serviços da reserva são apagados em cascata (ON DELETE CASCADE)
const apagar = async (id) => {
  if (!(await reservas.apagar(id))) throw new HttpError(404, 'Reserva não encontrada.');
};

// ---------- relação m:n com os serviços ----------

const listarServicos = async (id) => {
  await obterOuFalhar(id);
  return reservas.listarServicos(id);
};

const adicionarServico = async (id, { servicoId, quantidade }) => {
  await obterOuFalhar(id);
  const servico = await servicos.obter(servicoId);
  if (!servico) throw new HttpError(404, 'Serviço não encontrado.');
  if (await reservas.obterServico(id, servicoId)) throw new HttpError(409, 'A reserva já tem este serviço.');
  await reservas.adicionarServico(id, servicoId, quantidade || 1, servico.preco);
  await recalcularValor(id);
  return reservas.obterServico(id, servicoId);
};

const removerServico = async (id, servicoId) => {
  if (!(await reservas.removerServico(id, servicoId))) {
    throw new HttpError(404, 'A reserva não tem este serviço.');
  }
  await recalcularValor(id);
};

module.exports = {
  listar, obter, criar, atualizar, apagar, listarServicos, adicionarServico, removerServico,
};
