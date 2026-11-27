// Junta as rotas de todos os recursos
const express = require('express');

const router = express.Router();

router.use('/alojamentos', require('./alojamentos'));
router.use('/hospedes', require('./hospedes'));
router.use('/reservas', require('./reservas'));
router.use('/servicos', require('./servicos'));

module.exports = router;
