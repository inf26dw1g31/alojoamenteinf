// Rotas de /reservas
const express = require('express');
const controller = require('../controllers/reservaController');

const router = express.Router();

router.get('/', controller.listar);
router.post('/', controller.criar);
router.get('/:id', controller.obter);
router.put('/:id', controller.atualizar);
router.delete('/:id', controller.apagar);

// Relação m:n com os serviços extra (tabela reserva_servico)
router.get('/:id/servicos', controller.listarServicos);
router.post('/:id/servicos', controller.adicionarServico);
router.delete('/:id/servicos/:servicoId', controller.removerServico);

module.exports = router;
