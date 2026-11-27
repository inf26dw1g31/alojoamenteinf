// Liga um pedido HTTP a uma função de serviço e envia a resposta.
// A função devolve [código HTTP, corpo]; os erros seguem para o middleware de erros.
const executar = (fn) => async (req, res, next) => {
  try {
    const [status, corpo] = await fn(req);
    if (status === 204) res.status(204).end();
    else res.status(status).json(corpo);
  } catch (err) {
    next(err);
  }
};

// Parâmetro de caminho como número (o validador já garantiu que é um inteiro >= 1)
const param = (req, nome = 'id') => Number(req.params[nome]);

module.exports = { executar, param };
