// Erros comuns: todas as respostas de erro são JSON com o formato { "message": "..." }.

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

// Erros do MySQL que têm um significado HTTP claro
const ERROS_MYSQL = {
  ER_ROW_IS_REFERENCED_2: [409, 'O recurso está a ser usado noutros registos e não pode ser apagado.'],
  ER_ROW_IS_REFERENCED: [409, 'O recurso está a ser usado noutros registos e não pode ser apagado.'],
  ER_NO_REFERENCED_ROW_2: [404, 'Um dos recursos referidos não existe.'],
  ER_NO_REFERENCED_ROW: [404, 'Um dos recursos referidos não existe.'],
  ER_DUP_ENTRY: [409, 'Já existe um registo com estes dados.'],
  ER_CHECK_CONSTRAINT_VIOLATED: [400, 'Dados inválidos.'],
};

// Rota que não existe no contrato
const naoEncontrado = (req, res) => {
  res.status(404).json({ message: 'Recurso não encontrado.' });
};

// eslint-disable-next-line no-unused-vars
const tratarErros = (err, req, res, next) => {
  if (err instanceof HttpError) {
    return res.status(err.status).json({ message: err.message });
  }
  // Erros do express-openapi-validator (pedido não cumpre o openapi.yaml)
  if (err.status && Array.isArray(err.errors)) {
    return res.status(err.status).json({
      message: err.message,
      errors: err.errors.map((e) => ({ path: e.path, message: e.message })),
    });
  }
  if (err.code && ERROS_MYSQL[err.code]) {
    const [status, message] = ERROS_MYSQL[err.code];
    return res.status(status).json({ message });
  }
  // Outros erros 4xx (por exemplo, JSON mal formado no corpo do pedido)
  if (err.status >= 400 && err.status < 500) {
    return res.status(err.status).json({ message: err.message });
  }
  console.error(err);
  return res.status(500).json({ message: 'Erro interno do servidor.' });
};

module.exports = { HttpError, naoEncontrado, tratarErros };
