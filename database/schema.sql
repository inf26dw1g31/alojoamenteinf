SET NAMES utf8mb4;

DROP SCHEMA IF EXISTS `alojamento_local`;
CREATE SCHEMA `alojamento_local` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE `alojamento_local`;

-- ---------------------------------------------------------------------
-- Tabelas
-- ---------------------------------------------------------------------
CREATE TABLE `alojamento` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `tipo` enum('barco','apartamento','quarto','moradia') NOT NULL,
  `localidade` varchar(60) NOT NULL,
  `morada` varchar(150) DEFAULT NULL,
  `capacidade` int NOT NULL,
  `preco_noite` decimal(8,2) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_alojamento_capacidade` CHECK (`capacidade` >= 1),
  CONSTRAINT `chk_alojamento_preco` CHECK (`preco_noite` >= 0)
) ENGINE=InnoDB;

CREATE TABLE `hospede` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `telefone` varchar(30) DEFAULT NULL,
  `nacionalidade` varchar(40) NOT NULL,
  `documento` varchar(40) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_hospede_email` (`email`)
) ENGINE=InnoDB;

CREATE TABLE `servico` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `nome` varchar(60) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `preco` decimal(8,2) NOT NULL,
  `tipo_preco` enum('por_pessoa','por_noite','por_reserva') NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_servico_preco` CHECK (`preco` >= 0)
) ENGINE=InnoDB;

-- Relações 1:n: cada reserva pertence a um alojamento e a um hóspede.
-- ON DELETE RESTRICT: não se pode apagar um alojamento ou um hóspede com reservas.
CREATE TABLE `reserva` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `alojamento_id` bigint NOT NULL,
  `hospede_id` bigint NOT NULL,
  `checkin` date NOT NULL,
  `checkout` date NOT NULL,
  `num_hospedes` int NOT NULL,
  `estado` enum('pendente','confirmada','cancelada','concluida') NOT NULL DEFAULT 'pendente',
  `valor_total` decimal(10,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_reserva_alojamento` (`alojamento_id`),
  KEY `idx_reserva_hospede` (`hospede_id`),
  KEY `idx_reserva_checkin` (`checkin`),
  CONSTRAINT `fk_reserva_alojamento` FOREIGN KEY (`alojamento_id`) REFERENCES `alojamento` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_reserva_hospede` FOREIGN KEY (`hospede_id`) REFERENCES `hospede` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_reserva_datas` CHECK (`checkout` > `checkin`),
  CONSTRAINT `chk_reserva_hospedes` CHECK (`num_hospedes` >= 1)
) ENGINE=InnoDB;

-- Relação m:n entre reserva e servico.
-- ON DELETE CASCADE na reserva: apagar uma reserva apaga os seus serviços.
-- ON DELETE RESTRICT no serviço: não se pode apagar um serviço usado em reservas.
CREATE TABLE `reserva_servico` (
  `reserva_id` bigint NOT NULL,
  `servico_id` bigint NOT NULL,
  `quantidade` int NOT NULL DEFAULT 1,
  `preco_unitario` decimal(8,2) NOT NULL,
  PRIMARY KEY (`reserva_id`, `servico_id`),
  KEY `idx_rs_servico` (`servico_id`),
  CONSTRAINT `fk_rs_reserva` FOREIGN KEY (`reserva_id`) REFERENCES `reserva` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_rs_servico` FOREIGN KEY (`servico_id`) REFERENCES `servico` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_rs_quantidade` CHECK (`quantidade` >= 1)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Dados (registados)
-- ---------------------------------------------------------------------

INSERT INTO `alojamento` (`nome`, `tipo`, `localidade`, `morada`, `capacidade`, `preco_noite`, `descricao`) VALUES
  ('Sleepboat Douro', 'barco', 'Vila Nova de Gaia', 'Cais de Gaia, 4400-111 Vila Nova de Gaia', 4, 120.00, 'Barco-casa com vista para a Ribeira'),
  ('Sleepboat Ribeira', 'barco', 'Porto', 'Cais da Ribeira, 4050-510 Porto', 2, 95.00, 'Barco para casais no centro histórico'),
  ('Sleepboat Afurada', 'barco', 'Vila Nova de Gaia', 'Marina da Afurada, 4400-554 Vila Nova de Gaia', 6, 160.00, 'Barco familiar junto à foz do Douro'),
  ('Barco Rabelo Pinhão', 'barco', 'Pinhão', 'Cais do Pinhão, 5085-034 Pinhão', 4, 140.00, 'Rabelo restaurado no coração do Douro vinhateiro'),
  ('Veleiro Tejo Azul', 'barco', 'Lisboa', 'Doca de Alcântara, 1350-352 Lisboa', 4, 150.00, 'Veleiro com vista para a Ponte 25 de Abril'),
  ('Casa-Barco Ria', 'barco', 'Aveiro', 'Cais do Botirão, 3800-001 Aveiro', 3, 110.00, 'Barco-casa nos canais da Ria de Aveiro'),
  ('Apartamento Aliados', 'apartamento', 'Porto', 'Avenida dos Aliados 120, 4000-064 Porto', 4, 85.00, 'T2 renovado no centro do Porto'),
  ('Apartamento Foz', 'apartamento', 'Porto', 'Rua do Passeio Alegre 50, 4150-570 Porto', 5, 110.00, 'T3 a dois minutos da praia'),
  ('Estúdio Cedofeita', 'apartamento', 'Porto', 'Rua de Cedofeita 300, 4050-180 Porto', 2, 55.00, 'Estúdio moderno numa rua pedonal'),
  ('Apartamento Alfama', 'apartamento', 'Lisboa', 'Rua de São Miguel 20, 1100-544 Lisboa', 4, 95.00, 'T2 com varanda sobre o Tejo'),
  ('Loft Bairro Alto', 'apartamento', 'Lisboa', 'Rua da Rosa 85, 1200-383 Lisboa', 2, 80.00, 'Loft no centro da vida noturna'),
  ('Apartamento Baixa de Coimbra', 'apartamento', 'Coimbra', 'Rua Ferreira Borges 40, 3000-180 Coimbra', 3, 60.00, 'T1 junto à Universidade'),
  ('Apartamento Marina de Lagos', 'apartamento', 'Lagos', 'Marina de Lagos, 8600-780 Lagos', 6, 130.00, 'T3 com piscina partilhada'),
  ('Apartamento Sé de Braga', 'apartamento', 'Braga', 'Rua D. Paio Mendes 15, 4700-424 Braga', 4, 65.00, 'T2 ao lado da Sé'),
  ('Estúdio Costa Nova', 'apartamento', 'Aveiro', 'Avenida José Estêvão 200, 3830-453 Ílhavo', 2, 70.00, 'Estúdio junto aos palheiros da Costa Nova'),
  ('Quarto Duplo Bonfim', 'quarto', 'Porto', 'Rua do Heroísmo 90, 4300-256 Porto', 2, 40.00, 'Quarto com casa de banho privada'),
  ('Quarto Single Bolhão', 'quarto', 'Porto', 'Rua Formosa 210, 4000-252 Porto', 1, 30.00, 'Quarto individual perto do Mercado do Bolhão'),
  ('Quarto Graça', 'quarto', 'Lisboa', 'Largo da Graça 30, 1170-165 Lisboa', 2, 50.00, 'Quarto com vista sobre a cidade'),
  ('Quarto Universidade', 'quarto', 'Coimbra', 'Rua Larga 10, 3000-370 Coimbra', 1, 28.00, 'Quarto económico para estudantes'),
  ('Quarto Jardim Faro', 'quarto', 'Faro', 'Rua de Santo António 75, 8000-283 Faro', 2, 45.00, 'Quarto com acesso ao jardim'),
  ('Quarto Avenida Central', 'quarto', 'Braga', 'Avenida Central 60, 4710-229 Braga', 2, 38.00, 'Quarto no centro de Braga'),
  ('Quarto Ria Formosa', 'quarto', 'Faro', 'Rua do Município 12, 8000-398 Faro', 3, 55.00, 'Quarto triplo perto da Ria Formosa'),
  ('Quarto Douro Vinhateiro', 'quarto', 'Peso da Régua', 'Rua da Ferreirinha 8, 5050-261 Peso da Régua', 2, 48.00, 'Quarto numa casa senhorial'),
  ('Moradia Quinta do Pinhão', 'moradia', 'Pinhão', 'Estrada Nacional 222, 5085-201 Pinhão', 8, 250.00, 'Moradia numa quinta com vinha'),
  ('Moradia Gerês', 'moradia', 'Terras de Bouro', 'Lugar do Campo do Gerês, 4840-030 Terras de Bouro', 6, 180.00, 'Casa de pedra no Parque Nacional'),
  ('Moradia Praia da Luz', 'moradia', 'Lagos', 'Rua da Calheta 3, 8600-157 Lagos', 8, 280.00, 'Moradia com piscina e vista mar'),
  ('Moradia Sintra', 'moradia', 'Sintra', 'Rua Barbosa du Bocage 20, 2710-517 Sintra', 6, 200.00, 'Casa histórica junto ao centro de Sintra'),
  ('Moradia Ponte de Lima', 'moradia', 'Ponte de Lima', 'Lugar da Feitosa, 4990-620 Ponte de Lima', 7, 160.00, 'Casa de campo junto ao rio Lima'),
  ('Moradia Monsaraz', 'moradia', 'Reguengos de Monsaraz', 'Rua Direita 5, 7200-175 Monsaraz', 5, 170.00, 'Casa alentejana com vista para o Alqueva'),
  ('Moradia Comporta', 'moradia', 'Alcácer do Sal', 'Estrada da Comporta, 7580-612 Comporta', 8, 300.00, 'Casa de praia entre arrozais');

INSERT INTO `hospede` (`nome`, `email`, `telefone`, `nacionalidade`, `documento`) VALUES
  ('Ana Ferreira', 'ana.ferreira@example.com', '+351 912 345 678', 'Portuguesa', 'CC 12345678'),
  ('João Martins', 'joao.martins@example.com', '+351 913 456 789', 'Portuguesa', 'CC 23456789'),
  ('Mariana Costa', 'mariana.costa@example.com', '+351 914 567 890', 'Portuguesa', 'CC 34567890'),
  ('Pedro Almeida', 'pedro.almeida@example.com', '+351 915 678 901', 'Portuguesa', 'CC 45678901'),
  ('Sofia Rodrigues', 'sofia.rodrigues@example.com', '+351 916 789 012', 'Portuguesa', 'CC 56789012'),
  ('Tiago Sousa', 'tiago.sousa@example.com', '+351 917 890 123', 'Portuguesa', 'CC 67890123'),
  ('Inês Carvalho', 'ines.carvalho@example.com', '+351 918 901 234', 'Portuguesa', 'CC 78901234'),
  ('Rui Pereira', 'rui.pereira@example.com', '+351 919 012 345', 'Portuguesa', 'CC 89012345'),
  ('Beatriz Lopes', 'beatriz.lopes@example.com', '+351 921 123 456', 'Portuguesa', 'CC 90123456'),
  ('Miguel Santos', 'miguel.santos@example.com', '+351 922 234 567', 'Portuguesa', 'CC 11223344'),
  ('Lucas Silva', 'lucas.silva@example.com', '+55 11 98765 4321', 'Brasileira', 'Passaporte BR123456'),
  ('Camila Oliveira', 'camila.oliveira@example.com', '+55 21 99876 5432', 'Brasileira', 'Passaporte BR234567'),
  ('Gabriel Souza', 'gabriel.souza@example.com', '+55 31 97654 3210', 'Brasileira', 'Passaporte BR345678'),
  ('Carmen García', 'carmen.garcia@example.com', '+34 612 345 678', 'Espanhola', 'DNI 12345678Z'),
  ('Javier López', 'javier.lopez@example.com', '+34 623 456 789', 'Espanhola', 'DNI 23456789X'),
  ('Lucía Fernández', 'lucia.fernandez@example.com', '+34 634 567 890', 'Espanhola', 'DNI 34567890Y'),
  ('Camille Dubois', 'camille.dubois@example.com', '+33 6 12 34 56 78', 'Francesa', 'Passaporte FR12AB345'),
  ('Antoine Martin', 'antoine.martin@example.com', '+33 6 23 45 67 89', 'Francesa', 'Passaporte FR23BC456'),
  ('Léa Bernard', 'lea.bernard@example.com', '+33 6 34 56 78 90', 'Francesa', 'Passaporte FR34CD567'),
  ('Emily Smith', 'emily.smith@example.com', '+44 7700 900123', 'Britânica', 'Passaporte GB123456789'),
  ('James Brown', 'james.brown@example.com', '+44 7700 900234', 'Britânica', 'Passaporte GB234567890'),
  ('Oliver Taylor', 'oliver.taylor@example.com', '+44 7700 900345', 'Britânica', 'Passaporte GB345678901'),
  ('Lukas Müller', 'lukas.muller@example.com', '+49 151 2345 6789', 'Alemã', 'Passaporte DE1234567'),
  ('Anna Schmidt', 'anna.schmidt@example.com', '+49 152 3456 7890', 'Alemã', 'Passaporte DE2345678'),
  ('Giulia Rossi', 'giulia.rossi@example.com', '+39 312 345 6789', 'Italiana', 'Passaporte IT1234567'),
  ('Marco Bianchi', 'marco.bianchi@example.com', '+39 323 456 7890', 'Italiana', 'Passaporte IT2345678'),
  ('Sarah Johnson', 'sarah.johnson@example.com', '+1 212 555 0147', 'Norte-americana', 'Passaporte US123456789'),
  ('Michael Williams', 'michael.williams@example.com', '+1 415 555 0198', 'Norte-americana', 'Passaporte US234567890'),
  ('Sanne de Vries', 'sanne.devries@example.com', '+31 6 12345678', 'Neerlandesa', 'Passaporte NL1234567'),
  ('Kenji Tanaka', 'kenji.tanaka@example.com', '+81 90 1234 5678', 'Japonesa', 'Passaporte JP1234567');

INSERT INTO `servico` (`nome`, `descricao`, `preco`, `tipo_preco`) VALUES
  ('Pequeno-almoço', 'Pequeno-almoço continental servido no alojamento', 12.50, 'por_pessoa'),
  ('Limpeza extra', 'Limpeza completa a meio da estadia', 25.00, 'por_reserva'),
  ('Transfer aeroporto', 'Transporte entre o aeroporto e o alojamento', 35.00, 'por_reserva'),
  ('Mudança de roupa de cama', 'Troca diária de lençóis e toalhas', 8.00, 'por_noite'),
  ('Estacionamento', 'Lugar de estacionamento reservado', 10.00, 'por_noite'),
  ('Berço de bebé', 'Berço com roupa de cama', 5.00, 'por_noite'),
  ('Animal de estimação', 'Estadia de um animal de estimação', 15.00, 'por_reserva'),
  ('Check-in antecipado', 'Entrada a partir das 10h00', 20.00, 'por_reserva'),
  ('Check-out tardio', 'Saída até às 16h00', 20.00, 'por_reserva'),
  ('Cesto de boas-vindas', 'Vinho do Porto e produtos regionais', 30.00, 'por_reserva'),
  ('Passeio de barco no Douro', 'Cruzeiro das seis pontes', 18.00, 'por_pessoa'),
  ('Prova de vinhos', 'Prova de vinhos numa cave de Gaia', 22.00, 'por_pessoa'),
  ('Aluguer de bicicletas', 'Bicicleta de cidade com cadeado', 12.00, 'por_noite'),
  ('Jantar romântico', 'Jantar a bordo para duas pessoas', 80.00, 'por_reserva'),
  ('Decoração de aniversário', 'Balões, flores e bolo', 45.00, 'por_reserva'),
  ('Visita guiada ao centro histórico', 'Visita a pé com guia local', 15.00, 'por_pessoa'),
  ('Lavandaria', 'Lavagem e secagem de uma carga de roupa', 10.00, 'por_reserva'),
  ('Aquecimento extra', 'Aquecedor adicional', 6.00, 'por_noite'),
  ('Kit de praia', 'Guarda-sol, cadeiras e toalhas de praia', 9.00, 'por_noite'),
  ('Aluguer de caiaque', 'Caiaque duplo com coletes', 25.00, 'por_reserva'),
  ('Massagem relaxante', 'Massagem de 60 minutos no alojamento', 55.00, 'por_pessoa'),
  ('Babysitting', 'Ama certificada por uma noite', 40.00, 'por_reserva'),
  ('Mercearia à chegada', 'Compras básicas entregues antes do check-in', 25.00, 'por_reserva'),
  ('Aula de culinária', 'Aula de pastéis de nata', 35.00, 'por_pessoa'),
  ('Passeio de jipe', 'Passeio de meio dia pela serra', 45.00, 'por_pessoa'),
  ('Toalhas de piscina', 'Conjunto de toalhas de piscina', 4.00, 'por_noite'),
  ('Churrasco', 'Kit de churrasco com carvão', 20.00, 'por_reserva'),
  ('Lenha para lareira', 'Cesto de lenha seca', 12.00, 'por_noite'),
  ('Wi-Fi premium', 'Ligação de alta velocidade dedicada', 5.00, 'por_noite'),
  ('Seguro de cancelamento', 'Reembolso total até 48 horas antes', 15.00, 'por_reserva');

INSERT INTO `reserva` (`alojamento_id`, `hospede_id`, `checkin`, `checkout`, `num_hospedes`, `estado`, `valor_total`) VALUES
  (1, 1, '2026-10-10', '2026-10-13', 2, 'concluida', 421.00),
  (2, 20, '2026-10-17', '2026-10-19', 2, 'concluida', 225.00),
  (7, 11, '2026-10-24', '2026-10-28', 3, 'concluida', 406.00),
  (24, 23, '2026-11-01', '2026-11-06', 6, 'concluida', 1330.00),
  (10, 14, '2026-11-06', '2026-11-09', 2, 'concluida', 315.00),
  (16, 2, '2026-11-12', '2026-11-14', 2, 'cancelada', 80.00),
  (3, 27, '2026-11-20', '2026-11-23', 5, 'concluida', 495.00),
  (1, 17, '2026-11-28', '2026-12-01', 2, 'confirmada', 465.00),
  (4, 25, '2026-12-01', '2026-12-03', 2, 'confirmada', 310.00),
  (8, 3, '2026-12-01', '2026-12-05', 4, 'confirmada', 480.00),
  (5, 21, '2026-12-03', '2026-12-06', 3, 'confirmada', 520.00),
  (13, 12, '2026-12-05', '2026-12-12', 5, 'confirmada', 1001.00),
  (25, 4, '2026-12-06', '2026-12-08', 4, 'pendente', 540.00),
  (2, 29, '2026-12-08', '2026-12-10', 2, 'confirmada', 235.00),
  (11, 18, '2026-12-08', '2026-12-11', 2, 'cancelada', 240.00),
  (17, 13, '2026-12-10', '2026-12-15', 1, 'confirmada', 210.00),
  (6, 5, '2026-12-12', '2026-12-14', 2, 'pendente', 245.00),
  (27, 28, '2026-12-15', '2026-12-19', 5, 'confirmada', 1075.00),
  (1, 9, '2026-12-18', '2026-12-21', 2, 'confirmada', 429.00),
  (24, 6, '2026-12-22', '2026-12-27', 8, 'confirmada', 1310.00),
  (26, 24, '2026-12-26', '2027-01-01', 7, 'confirmada', 1720.00),
  (9, 30, '2026-12-29', '2027-01-02', 2, 'pendente', 240.00),
  (3, 7, '2026-12-30', '2027-01-02', 6, 'confirmada', 505.00),
  (14, 15, '2027-01-04', '2027-01-07', 3, 'pendente', 195.00),
  (20, 19, '2027-01-08', '2027-01-12', 2, 'confirmada', 212.00),
  (12, 16, '2027-01-12', '2027-01-14', 2, 'pendente', 120.00),
  (28, 8, '2027-01-15', '2027-01-18', 6, 'confirmada', 690.00),
  (29, 26, '2027-01-22', '2027-01-26', 4, 'pendente', 680.00),
  (30, 22, '2027-02-05', '2027-02-10', 8, 'confirmada', 1525.00),
  (4, 10, '2027-02-12', '2027-02-14', 3, 'pendente', 295.00);

INSERT INTO `reserva_servico` (`reserva_id`, `servico_id`, `quantidade`, `preco_unitario`) VALUES
  (1, 1, 1, 12.50),
  (1, 11, 1, 18.00),
  (2, 3, 1, 35.00),
  (3, 12, 1, 22.00),
  (4, 28, 1, 12.00),
  (4, 27, 1, 20.00),
  (5, 16, 1, 15.00),
  (7, 6, 1, 5.00),
  (8, 1, 1, 12.50),
  (8, 14, 1, 80.00),
  (9, 10, 1, 30.00),
  (10, 5, 1, 10.00),
  (11, 3, 2, 35.00),
  (12, 19, 1, 9.00),
  (12, 26, 1, 4.00),
  (13, 25, 1, 45.00),
  (14, 15, 1, 45.00),
  (16, 13, 1, 12.00),
  (17, 20, 1, 25.00),
  (18, 21, 1, 55.00),
  (19, 1, 1, 12.50),
  (19, 12, 1, 22.00),
  (20, 28, 1, 12.00),
  (21, 22, 1, 40.00),
  (22, 29, 1, 5.00),
  (23, 2, 1, 25.00),
  (25, 4, 1, 8.00),
  (27, 24, 1, 35.00),
  (29, 23, 1, 25.00),
  (30, 30, 1, 15.00);
