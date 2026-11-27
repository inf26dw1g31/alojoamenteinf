// Controller de reserva: CRUD e relação m:n com os serviços extra.
const service = require('../services/reservaService');
const { executar, param } = require('./executar');

module.exports = {
  listar: executar(async (req) => [200, await service.listar(req.query)]),
  obter: executar(async (req) => [200, await service.obter(param(req))]),
  criar: executar(async (req) => [201, await service.criar(req.body)]),
  atualizar: executar(async (req) => [200, await service.atualizar(param(req), req.body)]),
  apagar: executar(async (req) => [204, await service.apagar(param(req))]),
  listarServicos: executar(async (req) => [200, await service.listarServicos(param(req))]),
  adicionarServico: executar(async (req) => [201, await service.adicionarServico(param(req), req.body)]),
  removerServico: executar(async (req) => [204, await service.removerServico(param(req), param(req, 'servicoId'))]),
};
