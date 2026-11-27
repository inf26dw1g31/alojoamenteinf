// Controller de alojamento: traduz pedidos HTTP em chamadas ao serviço.
const service = require('../services/alojamentoService');
const { executar, param } = require('./executar');

module.exports = {
  listar: executar(async (req) => [200, await service.listar(req.query)]),
  obter: executar(async (req) => [200, await service.obter(param(req))]),
  criar: executar(async (req) => [201, await service.criar(req.body)]),
  atualizar: executar(async (req) => [200, await service.atualizar(param(req), req.body)]),
  apagar: executar(async (req) => [204, await service.apagar(param(req))]),
  listarReservas: executar(async (req) => [200, await service.listarReservas(param(req))]),
};
