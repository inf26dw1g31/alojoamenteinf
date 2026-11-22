USE alojamentos;

CREATE TEMPORARY TABLE seed_numbers AS
WITH RECURSIVE nums(n) AS (
  SELECT 1
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 30
)
SELECT n FROM nums;

INSERT INTO alojamento (nome, localidade, tipo, capacidade)
SELECT CONCAT('Alojamento ', n),
       ELT(MOD(n, 4) + 1, 'Porto', 'Braga', 'Aveiro', 'Lisboa'),
       ELT(MOD(n, 4) + 1, 'barco', 'apartamento', 'quarto', 'moradia'),
       MOD(n, 8) + 1
FROM seed_numbers;

INSERT INTO hospede (nome, nacionalidade, email)
SELECT CONCAT('Hóspede ', n),
       ELT(MOD(n, 5) + 1, 'Portugal', 'Brasil', 'França', 'Espanha', 'Alemanha'),
       CONCAT('hospede', n, '@example.test')
FROM seed_numbers;

INSERT INTO servico_extra (nome, preco)
SELECT CONCAT(ELT(MOD(n, 3) + 1, 'Pequeno-almoço ', 'Limpeza ', 'Transfer '), n),
       ROUND(MOD(n, 5) * 12.50 + 10.00, 2)
FROM seed_numbers;

INSERT INTO reserva (alojamento_id, hospede_id, checkin, checkout, estado)
SELECT MOD(n - 1, 30) + 1,
       MOD(n + 4, 30) + 1,
       DATE_ADD('2026-01-01', INTERVAL n DAY),
       DATE_ADD('2026-01-01', INTERVAL n + 3 DAY),
       ELT(MOD(n, 4) + 1, 'pendente', 'confirmada', 'cancelada', 'concluida')
FROM seed_numbers;

INSERT INTO reserva_servico (reserva_id, servico_id)
SELECT n, MOD(n - 1, 30) + 1
FROM seed_numbers;

INSERT INTO reserva_servico (reserva_id, servico_id)
SELECT n, MOD(n, 30) + 1
FROM seed_numbers;
