DROP DATABASE IF EXISTS plataforma_eventos;

CREATE DATABASE plataforma_eventos;

USE plataforma_eventos;

CREATE TABLE organizador(
id_organizador INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR(100) NOT NULL,
tipo_pessoa ENUM('FÍSICA', 'JURÍDICA') NOT NULL,
documento VARCHAR(18) NOT NULL UNIQUE,
email VARCHAR(120) NOT NULL UNIQUE 
)ENGINE=InnoDB;

CREATE TABLE local_evento(
id_local INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(120) NOT NULL,
cep INT NOT NULL,
logradouro VARCHAR(200) NOT NULL,
numero INT,
bairro VARCHAR(50),
cidade VARCHAR(50),
uf VARCHAR(2),
capacidade INT NOT NULL,
CONSTRAINT ck_local_capacidade CHECK (capacidade > 0)
)ENGINE=InnoDB;


CREATE TABLE evento(
id_evento INT AUTO_INCREMENT PRIMARY KEY,
id_organizador INT NOT NULL,
id_local INT NOT NULL,
titulo VARCHAR(100) NOT NULL,
descricao VARCHAR(200),
categoria VARCHAR(150) NOT NULL,
data_inicio DATETIME NOT NULL,
data_fim DATETIME NOT NULL,
status ENUM('AGENDADO', 'EM ANDAMENTO', 'ENCERRADO', 'CANCELADO') 
			NOT NULL DEFAULT 'AGENDADO',
CONSTRAINT fk_evento_org FOREIGN KEY (id_organizador)
 REFERENCES organizador (id_organizador),
CONSTRAINT fk_evento_local FOREIGN KEY (id_local) 
REFERENCES local_evento (id_local),
CONSTRAINT ck_evento_datas CHECK (data_fim > data_iniciO)
)ENGINE=InnoDB;


CREATE TABLE lote(
id_lote INT AUTO_INCREMENT PRIMARY KEY,
id_evento INT NOT NULL,
nome_lote VARCHAR(60) NOT NULL,
preco_unitario DECIMAL(10,2) NOT NULL,
qtd_total INT NOT NULL,
qtd_disponivel INT NOT NULL,
venda_inicio DATETIME NOT NULL,
venda_fim DATETIME NOT NULL,
CONSTRAINT fk_lote_evento FOREIGN KEY (id_evento) REFERENCES evento (id_evento),
CONSTRAINT ck_lote_preco CHECK (preco_unitario >= 0),
CONSTRAINT ck_lote_qnt CHECK (qtd_disponivel BETWEEN 0 AND qtd_total),
CONSTRAINT ck_lote_venda CHECK 	(venda_fim > venda_inicio)
)ENGINE=InnoDB;


CREATE TABLE participante(
id_participante INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(150) NOT NULL,
cpf CHAR(11) NOT NULL UNIQUE,
email VARCHAR(120) NOT NULL UNIQUE,
telefone VARCHAR(15)
);


CREATE TABLE pedido (
id_pedido INT AUTO_INCREMENT PRIMARY KEY,
id_participante INT NOT NULL,
data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
status ENUM('Pendente','Pago','Cancelado','Estornado') NOT NULL DEFAULT 'Pendente',
valor_total DECIMAL(10,2) NOT NULL DEFAULT 0,
taxa_servico DECIMAL(10,2) NOT NULL DEFAULT 0,
CONSTRAINT fk_pedido_part FOREIGN KEY (id_participante) REFERENCES participante (id_participante)
  )ENGINE=InnoDB;
  

CREATE TABLE item_pedido (
id_item INT AUTO_INCREMENT PRIMARY KEY,
id_pedido INT NOT NULL,
id_lote INT NOT NULL,
quantidade INT NOT NULL,
preco_unitario DECIMAL(10,2) NOT NULL,
CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
CONSTRAINT fk_item_lote FOREIGN KEY (id_lote) REFERENCES lote (id_lote),
CONSTRAINT ck_item_qtd CHECK (quantidade > 0)
  )ENGINE=InnoDB;
  
  
CREATE TABLE pagamento (
id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
id_pedido INT NOT NULL UNIQUE, -- UNIQUE garante a relação 1:1
metodo ENUM('PIX','Cartão de Crédito','Boleto') NOT NULL,
data_confirmacao DATETIME NOT NULL,
valor_liquidado DECIMAL(10,2) NOT NULL,
CONSTRAINT fk_pag_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido)
)ENGINE=InnoDB;

-- histórico de alteração de preço (preenchido pela trigger trg_auditoria_preco_lote)
CREATE TABLE log_alteracao_preco (
id_log INT AUTO_INCREMENT PRIMARY KEY,
id_lote INT NOT NULL,
usuario VARCHAR(100) NOT NULL,
data_alteracao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
preco_antigo DECIMAL(10,2) NOT NULL,
preco_novo DECIMAL(10,2) NOT NULL,
CONSTRAINT fk_log_lote FOREIGN KEY (id_lote) REFERENCES lote (id_lote)
)ENGINE=InnoDB;


-- facilita a busca e filtragem dos eventos pela data de inicio.
CREATE INDEX idx_evento_data
on evento(data_inicio);


-- facilita a busca pelo status como pago, cancelado e estornado.
CREATE INDEX idx_pedido_status
ON pedido(status);