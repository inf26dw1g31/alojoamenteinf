CREATE DATABASE IF NOT EXISTS alojamentos
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE alojamentos;

CREATE TABLE IF NOT EXISTS alojamento (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  localidade VARCHAR(100) NOT NULL,
  tipo ENUM('barco', 'apartamento', 'quarto', 'moradia') NOT NULL,
  capacidade INT UNSIGNED NOT NULL,
  nome VARCHAR(150) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT chk_alojamento_capacidade CHECK (capacidade > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS hospede (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  nacionalidade VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_hospede_email (email)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reserva (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  alojamento_id INT UNSIGNED NOT NULL,
  hospede_id INT UNSIGNED NOT NULL,
  checkin DATE NOT NULL,
  checkout DATE NOT NULL,
  estado ENUM('pendente', 'confirmada', 'cancelada', 'concluida') NOT NULL DEFAULT 'pendente',
  PRIMARY KEY (id),
  CONSTRAINT fk_reserva_alojamento FOREIGN KEY (alojamento_id) REFERENCES alojamento(id),
  CONSTRAINT fk_reserva_hospede FOREIGN KEY (hospede_id) REFERENCES hospede(id),
  CONSTRAINT chk_reserva_datas CHECK (checkout > checkin),
  INDEX idx_reserva_alojamento_datas (alojamento_id, checkin, checkout),
  INDEX idx_reserva_hospede (hospede_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS servico_extra (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  preco DECIMAL(10,2) UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_servico_extra_nome (nome),
  CONSTRAINT chk_servico_extra_preco CHECK (preco >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reserva_servico (
  reserva_id INT UNSIGNED NOT NULL,
  servico_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (reserva_id, servico_id),
  CONSTRAINT fk_reserva_servico_reserva FOREIGN KEY (reserva_id) REFERENCES reserva(id) ON DELETE CASCADE,
  CONSTRAINT fk_reserva_servico_servico FOREIGN KEY (servico_id) REFERENCES servico_extra(id) ON DELETE CASCADE
) ENGINE=InnoDB;
