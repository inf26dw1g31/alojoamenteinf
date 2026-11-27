// Rotas de /hospedes
const express = require('express');
const controller = require('../controllers/hospedeController');

const router = express.Router();

router.get('/', controller.listar);
router.post('/', controller.criar);
router.get('/:id', controller.obter);
router.put('/:id', controller.atualizar);
router.delete('/:id', controller.apagar);
router.get('/:id/reservas', controller.listarReservas); // relação 1:n

module.exports = router;
