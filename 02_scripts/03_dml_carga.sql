use plataforma_eventos;
INSERT INTO organizador (id_organizador, nome, tipo_pessoa, documento, email) VALUES
(1, 'Produtora Palco Livre Ltda',   'JURÍDICA', '11.222.333/0001-81', 'contato@palcolivre.com.br'),
(2, 'Maria Fernanda Souza',         'FÍSICA',   '529.982.247-25',     'maria.souza@email.com'),
(3, 'Instituto Saber Mais',         'JURÍDICA', '22.333.444/0001-55', 'eventos@sabermais.org.br'),
(4, 'Rafael Lima Eventos ME',       'JURÍDICA', '33.444.555/0001-22', 'rafael@limaeventos.com.br');


INSERT INTO local_evento
(id_local, nome, logradouro, numero, bairro, cidade, uf, cep, capacidade) VALUES
(1, 'Espaço Vila Sonora',            'Av. das Nações',         '1500', 'Barra Funda',    'São Paulo',          'SP', '01140000', 5000),
(2, 'Auditório Milton Santos',       'Rua do Conhecimento',    '200',  'Butantã',        'São Paulo',          'SP', '05508000', 400),
(3, 'Arena Mogi Esportes',           'Av. Vereador Narciso',   '900',  'Centro',         'Mogi das Cruzes',    'SP', '08780000', 3000),
(4, 'Centro de Convenções Paulista', 'Av. Paulista',           '2100', 'Bela Vista',     'São Paulo',          'SP', '01310300', 1200),
(5, 'Teatro Alameda',                'Rua Alameda do Teatro',  '45',   'Gonzaga',        'Santos',             'SP', '11060000', 600);


INSERT INTO evento
 (id_evento, id_organizador, id_local, titulo, descricao, categoria, data_inicio, data_fim, status) VALUES
(1,  1, 1, 'Festival Sons do Verão',             'Festival de música com atrações nacionais.',          'Show',     '2027-01-23 18:00:00', '2027-01-24 02:00:00', 'Agendado'),
(2,  3, 2, 'Workshop de Banco de Dados MySQL',   'Modelagem, SQL e programação no MySQL 8.',            'Workshop', '2026-12-05 09:00:00', '2026-12-05 17:00:00', 'Agendado'),
(3,  3, 2, 'Palestra IA e o Futuro do Trabalho', 'Como a inteligência artificial muda as profissões.', 'Palestra', '2026-12-12 19:00:00', '2026-12-12 21:30:00', 'Agendado'),
(4,  4, 3, 'Corrida Mogi 10K',                   'Corrida de rua de 10 km pela cidade.',                'Esporte',  '2027-02-07 06:00:00', '2027-02-07 11:00:00', 'Agendado'),
(5,  2, 5, 'Noite do Jazz',                      'Noite de jazz com quartetos convidados.',             'Show',     '2026-12-18 20:00:00', '2026-12-18 23:30:00', 'Agendado'),
(6,  3, 4, 'Congresso de Tecnologia Educacional','Dois dias de palestras sobre tecnologia na escola.',  'Palestra', '2027-03-15 08:00:00', '2027-03-16 18:00:00', 'Agendado'),
(7,  1, 1, 'Festival de Rock Independente',      'Bandas independentes de todo o Brasil.',              'Show',     '2026-10-10 17:00:00', '2026-10-10 23:00:00', 'Encerrado'),
(8,  3, 2, 'Maratona de Programação',            'Competição de programação em equipes.',               'Workshop', '2026-11-14 08:00:00', '2026-11-14 18:00:00', 'Encerrado'),
(9,  4, 3, 'Torneio de Vôlei de Praia',          'Torneio amador com 32 duplas.',                       'Esporte',  '2027-04-10 09:00:00', '2027-04-10 18:00:00', 'Agendado'),
(10, 2, 5, 'Stand-up Comedy Night',              'Noite de comédia com cinco humoristas.',              'Show',     '2026-11-28 21:00:00', '2026-11-28 23:00:00', 'Agendado'),
(11, 2, 5, 'Peça Teatral: Memórias de Santos',   'Espetáculo cancelado por indisponibilidade do elenco.','Show',    '2026-12-20 20:00:00', '2026-12-20 22:30:00', 'Cancelado');

-- Lotes: como as triggers já existem (script 02), a trg_lote_insert valida
-- cada lote contra a capacidade do local. Todo lote começa com o estoque
-- cheio (qtd_disponivel = qtd_total); a baixa é feita pela trigger
-- trg_atualizar_estoque_apos_venda quando os itens de pedido são inseridos.
INSERT INTO lote
 (id_lote, id_evento, nome_lote, preco_unitario, qtd_total, qtd_disponivel, venda_inicio, venda_fim) VALUES
(1,  1,  '1º Lote Pista',       120.00, 2000, 2000, '2026-09-01 00:00:00', '2026-12-15 23:59:59'),
(2,  1,  'Lote VIP',            280.00,  500,  500, '2026-09-01 00:00:00', '2027-01-22 23:59:59'),
(3,  1,  'Meia-Entrada',         60.00,  500,  500, '2026-09-01 00:00:00', '2027-01-22 23:59:59'),
(4,  2,  '1º Lote',              90.00,  100,  100, '2026-10-01 00:00:00', '2026-12-04 23:59:59'),
(5,  2,  'Lote Estudante',       45.00,   50,   50, '2026-10-01 00:00:00', '2026-12-04 23:59:59'),
(6,  3,  'Ingresso Geral',       40.00,  200,  200, '2026-10-15 00:00:00', '2026-12-11 23:59:59'),
(7,  4,  '1º Lote Inscrição',    80.00,  500,  500, '2026-09-01 00:00:00', '2026-10-31 23:59:59'),  
(8,  4,  '2º Lote Inscrição',   110.00,  500,  500, '2026-11-01 00:00:00', '2027-02-06 23:59:59'),
(9,  5,  'Plateia',             150.00,  300,  300, '2026-10-20 00:00:00', '2026-12-17 23:59:59'),
(10, 5,  'Camarote',            250.00,   50,   50, '2026-10-20 00:00:00', '2026-12-17 23:59:59'),
(11, 6,  'Passe 2 Dias',        300.00,  400,  400, '2026-10-01 00:00:00', '2027-03-14 23:59:59'),
(12, 6,  'Passe Estudante',     150.00,  200,  200, '2026-10-01 00:00:00', '2027-03-14 23:59:59'),
(13, 7,  'Pista',                80.00, 1000, 1000, '2026-07-01 00:00:00', '2026-10-10 17:00:00'),
(14, 8,  'Inscrição',            30.00,  100,  100, '2026-09-15 00:00:00', '2026-11-13 23:59:59'),
(15, 9,  'Inscrição por Dupla', 200.00,  200,  200, '2027-01-02 00:00:00', '2027-04-09 23:59:59'),  
(16, 10, 'Ingresso',             70.00,  150,  150, '2026-11-01 00:00:00', '2026-11-27 23:59:59'),
(17, 11, 'Ingresso',            100.00,  100,  100, '2026-10-01 00:00:00', '2026-11-27 23:59:59');

INSERT INTO participante (id_participante, nome, cpf, email, telefone) VALUES
(1,  'Ana Beatriz Lima',      '52998224725', 'ana.lima@email.com',       '11987654321'),
(2,  'Bruno Carvalho',        '11144477735', 'bruno.carvalho@email.com', '11976543210'),
(3,  'Camila Rocha',          '39053344705', 'camila.rocha@email.com',   '11965432109'),
(4,  'Diego Martins',         '86288366757', 'diego.martins@email.com',  '11954321098'),
(5,  'Eduarda Nunes',         '45317828791', 'eduarda.nunes@email.com',  '11943210987'),
(6,  'Felipe Araújo',         '98765432100', 'felipe.araujo@email.com',  '11932109876'),
(7,  'Gabriela Torres',       '12345678909', 'gabriela.torres@email.com','11921098765'),
(8,  'Henrique Alves',        '74412583969', 'henrique.alves@email.com', '11910987654'),
(9,  'Isabela Moreira',       '30598267400', 'isabela.moreira@email.com','11909876543'),
(10, 'João Pedro Ribeiro',    '61947208347', 'joao.ribeiro@email.com',   '11998765432'),
(11, 'Larissa Mendes',        '28057319806', 'larissa.mendes@email.com', '11987651234'),
(12, 'Marcos Vinícius Pires', '93651482077', 'marcos.pires@email.com',   NULL);


-- Pedidos 10 e 12 entram como Pendente/Pago e mudam de status no fim do
-- script, para que a trigger trg_pedido_update devolva os ingressos ao
-- estoque (como aconteceria num cancelamento ou estorno real).
INSERT INTO pedido (id_pedido, id_participante, data_pedido, status, valor_total, taxa_servico) VALUES
(1,  1,  '2026-09-10 14:20:00', 'Pago',      160.00, 16.00),
(2,  2,  '2026-09-15 19:05:00', 'Pago',      320.00, 25.60),
(3,  3,  '2026-10-01 10:00:00', 'Pago',      140.00, 14.00),   -- 2 eventos diferentes
(4,  4,  '2026-10-20 09:10:00', 'Pago',       90.00,  9.00),
(5,  5,  '2026-10-25 16:30:00', 'Pago',      300.00, 24.00),
(6,  6,  '2026-11-02 11:18:00', 'Pago',      180.00, 18.00),
(7,  7,  '2026-11-05 20:00:00', 'Pendente',  300.00, 24.00),
(8,  8,  '2026-11-06 21:44:00', 'Pago',      250.00, 20.00),
(9,  1,  '2026-11-08 08:10:00', 'Pago',      120.00, 12.00),
(10, 9,  '2026-11-09 13:00:00', 'Pendente',  600.00, 48.00),   -- vira Cancelado no fim
(11, 10, '2026-11-10 15:00:00', 'Pago',      450.00, 36.00),   -- 2 lotes do mesmo evento
(12, 2,  '2026-11-12 18:28:00', 'Pago',      140.00, 14.00),   -- vira Estornado no fim
(13, 3,  '2026-11-15 22:10:00', 'Pendente',  280.00, 22.40),
(14, 5,  '2026-11-16 12:38:00', 'Pago',      220.00, 17.60),
(15, 6,  '2026-11-18 09:50:00', 'Pago',      110.00, 11.00);

INSERT INTO item_pedido (id_item, id_pedido, id_lote, quantidade, preco_unitario) VALUES
(1,  1,  13, 2,  80.00),
(2,  2,  13, 4,  80.00),
(3,  3,  13, 1,  80.00),
(4,  3,  14, 2,  30.00),
(5,  4,  14, 3,  30.00),
(6,  5,  1,  2, 120.00),
(7,  5,  3,  1,  60.00),
(8,  6,  4,  2,  90.00),
(9,  7,  9,  2, 150.00),
(10, 8,  10, 1, 250.00),
(11, 9,  6,  3,  40.00),
(12, 10, 11, 2, 300.00),
(13, 11, 11, 1, 300.00),
(14, 11, 12, 1, 150.00),
(15, 12, 16, 2,  70.00),
(16, 13, 16, 4,  70.00),
(17, 14, 8,  2, 110.00),
(18, 15, 8,  1, 110.00);

INSERT INTO pagamento (id_pagamento, id_pedido, metodo, data_confirmacao, valor_liquidado) VALUES
(1,  1,  'PIX',               '2026-09-10 14:22:10', 144.00),
(2,  2,  'Cartão de Crédito', '2026-09-15 19:07:45', 294.40),
(3,  3,  'PIX',               '2026-10-01 10:03:12', 126.00),
(4,  4,  'Boleto',            '2026-10-22 09:15:00',  81.00),
(5,  5,  'PIX',               '2026-10-25 16:31:20', 276.00),
(6,  6,  'Cartão de Crédito', '2026-11-02 11:20:05', 162.00),
(7,  8,  'PIX',               '2026-11-06 21:45:33', 230.00),
(8,  9,  'PIX',               '2026-11-08 08:12:41', 108.00),
(9,  11, 'Cartão de Crédito', '2026-11-10 15:02:19', 414.00),
(10, 12, 'PIX',               '2026-11-12 18:30:00', 126.00),
(11, 14, 'PIX',               '2026-11-16 12:40:50', 202.40),
(12, 15, 'Boleto',            '2026-11-19 10:00:00',  99.00);

-- Cancelamento e estorno: a trg_pedido_update devolve os ingressos ao estoque.
UPDATE pedido SET status = 'Cancelado' WHERE id_pedido = 10;
UPDATE pedido SET status = 'Estornado' WHERE id_pedido = 12;


-- =====================================================================
-- TESTE DA BARREIRA DE CAPACIDADE (trg_lote_insert / trg_update_lotes)
-- Fica comentado para não interromper a carga. O evento 2 acontece no
-- Auditório Milton Santos (capacidade 400) e já tem 150 ingressos em
-- lotes. Um lote de 300 ultrapassa a capacidade e é bloqueado:
-- Error 1644 'Atingiu a capacidade do local.'
-- =====================================================================
-- INSERT INTO lote (id_evento, nome_lote, preco_unitario, qtd_total, qtd_disponivel, venda_inicio, venda_fim)
-- VALUES (2, 'Lote Extra', 90.00, 300, 300, '2026-10-01 00:00:00', '2026-12-04 23:59:59');

-- Mesmo teste no UPDATE: aumentar o lote 5 para 400 passa da capacidade.
-- Error 1644 'Ultrapassou a capacidade do local.'
-- UPDATE lote SET qtd_total = 400, qtd_disponivel = 400 WHERE id_lote = 5;


-- =====================================================================
-- UPDATE e DELETE de demonstração (integridade referencial)
-- Ficam comentados para não alterar a massa de dados usada nos testes.
-- Para demonstrar, selecione o comando sem o "-- " e execute.
-- =====================================================================

-- UPDATE 1: atualiza o telefone de um participante (dado sem dependência,
-- a alteração é aceita normalmente).
-- UPDATE participante SET telefone = '11912345678' WHERE id_participante = 12;

-- UPDATE 2: tenta trocar o evento 1 para um local que não existe.
-- A FK fk_evento_local bloqueia: Error 1452 (Cannot add or update a child
-- row: a foreign key constraint fails).
-- UPDATE evento SET id_local = 99 WHERE id_evento = 1;

-- DELETE 1: remove um participante que não tem pedidos (id 12).
-- Como nenhuma tabela depende dele, a exclusão é aceita.
-- DELETE FROM participante WHERE id_participante = 12;

-- DELETE 2: tenta remover o organizador 1, que tem eventos cadastrados.
-- A FK fk_evento_org bloqueia: Error 1451 (Cannot delete or update a parent
-- row: a foreign key constraint fails), então não fica evento "órfão".
-- DELETE FROM organizador WHERE id_organizador = 1;
