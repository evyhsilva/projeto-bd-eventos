USE plataforma_eventos;

-- =====================================================================
-- TRIGGERS
-- Este script (02) roda ANTES da carga (03). Assim as triggers já estão
-- ativas quando os dados de exemplo entram e funcionam como barreira:
-- nenhum lote é gravado se a soma dos lotes do evento passar da
-- capacidade máxima do local, e o estoque dos lotes é baixado
-- automaticamente a cada item de pedido inserido.
-- =====================================================================

-- trg_lote_insert (BEFORE INSERT em lote)
-- Valida, ANTES de gravar, se a soma dos lotes do evento cabe na
-- capacidade do local. Se qtd_disponivel vier nula, assume qtd_total.
-- (Não sobrescreve um valor informado, para não perder o estoque real.)
DELIMITER $$
CREATE TRIGGER trg_lote_insert
BEFORE INSERT ON lote
FOR EACH ROW
BEGIN
    DECLARE cap_local INT;
    DECLARE soma_lotes INT;

    IF NEW.qtd_disponivel IS NULL THEN
        SET NEW.qtd_disponivel = NEW.qtd_total;
    END IF;

    SELECT l.capacidade INTO cap_local
      FROM evento e
      JOIN local_evento l ON e.id_local = l.id_local
     WHERE e.id_evento = NEW.id_evento;

    SELECT COALESCE(SUM(qtd_total), 0) INTO soma_lotes
      FROM lote
     WHERE id_evento = NEW.id_evento;

    IF (soma_lotes + NEW.qtd_total) > cap_local THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
        'Atingiu a capacidade do local.';
    END IF;
END$$
DELIMITER ;


-- trg_update_lotes (BEFORE UPDATE em lote)
-- Se a quantidade total de um lote for alterada, impede que a soma dos
-- lotes do evento ultrapasse a capacidade do local.
DELIMITER $$
CREATE TRIGGER trg_update_lotes
BEFORE UPDATE ON lote
FOR EACH ROW
BEGIN
    DECLARE cap_local INT;
    DECLARE soma_outros_lotes INT;

    IF NEW.qtd_total <> OLD.qtd_total THEN
        SELECT l.capacidade INTO cap_local
          FROM evento e
          JOIN local_evento l ON e.id_local = l.id_local
         WHERE e.id_evento = NEW.id_evento;

        SELECT COALESCE(SUM(qtd_total), 0) INTO soma_outros_lotes
          FROM lote
         WHERE id_evento = NEW.id_evento
           AND id_lote <> NEW.id_lote;

        IF (soma_outros_lotes + NEW.qtd_total) > cap_local THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'Ultrapassou a capacidade do local.';
        END IF;
    END IF;
END$$
DELIMITER ;


-- trg_atualizar_estoque_apos_venda (AFTER INSERT em item_pedido)
-- Exigida no enunciado: DEPOIS que o item é gravado, subtrai a
-- quantidade comprada de qtd_disponivel do lote. Se não houver estoque
-- suficiente, o UPDATE não altera nenhuma linha e a trigger dispara um
-- erro, desfazendo também o INSERT do item.
DELIMITER $$
CREATE TRIGGER trg_atualizar_estoque_apos_venda
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE lote
       SET qtd_disponivel = qtd_disponivel - NEW.quantidade
     WHERE id_lote = NEW.id_lote
       AND qtd_disponivel >= NEW.quantidade;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
        'Lote esgotado ou sem estoque suficiente.';
    END IF;
END$$
DELIMITER ;


-- trg_pedido_update (AFTER UPDATE em pedido)
-- Quando o pedido passa para Cancelado ou Estornado, devolve os
-- ingressos ao estoque. É esta trigger que faz a devolução quando a
-- sp_cancelar_pedido muda o status (a procedure não devolve de novo,
-- evitando devolução em dobro).
DELIMITER $$
CREATE TRIGGER trg_pedido_update
AFTER UPDATE ON pedido
FOR EACH ROW
BEGIN
    IF OLD.status NOT IN ('Cancelado', 'Estornado')
       AND NEW.status IN ('Cancelado', 'Estornado') THEN
        UPDATE lote l
          JOIN (SELECT id_lote, SUM(quantidade) AS qtd
                  FROM item_pedido
                 WHERE id_pedido = NEW.id_pedido
                 GROUP BY id_lote) x ON x.id_lote = l.id_lote
           SET l.qtd_disponivel = l.qtd_disponivel + x.qtd;
    END IF;
END$$
DELIMITER ;


-- trg_auditoria_preco_lote (AFTER UPDATE em lote)
-- Exigida no enunciado: sempre que o preço unitário de um lote muda,
-- grava em log_alteracao_preco quem alterou, quando, o preço antigo e o
-- preço novo.
DELIMITER $$
CREATE TRIGGER trg_auditoria_preco_lote
AFTER UPDATE ON lote
FOR EACH ROW
BEGIN
    IF OLD.preco_unitario <> NEW.preco_unitario THEN
        INSERT INTO log_alteracao_preco
            (id_lote, usuario, data_alteracao, preco_antigo, preco_novo)
        VALUES
            (OLD.id_lote, CURRENT_USER(), NOW(), OLD.preco_unitario, NEW.preco_unitario);
    END IF;
END$$
DELIMITER ;


-- =====================================================================
-- FUNCTIONS, VIEWS E PROCEDURES
-- =====================================================================

DELIMITER $$

CREATE FUNCTION fn_verificar_estoque_critico(
    p_id_lote INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE quantidade INT;

    SELECT qtd_disponivel
    INTO quantidade
    FROM lote
    WHERE id_lote = p_id_lote;

    RETURN quantidade;
END$$

CREATE FUNCTION fn_calcular_taxa_servico(valor_base DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  IF valor_base <= 200 THEN
    RETURN ROUND(valor_base * 0.10, 2);
  END IF;
  RETURN ROUND(valor_base * 0.08, 2);
END$$ 


CREATE FUNCTION fn_lotacao_percentual_evento(p_id_evento INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
  DECLARE v_vendidos INT DEFAULT 0;
  DECLARE v_capacidade INT DEFAULT NULL;

  SELECT COALESCE(SUM(qtd_total - qtd_disponivel), 0)
    INTO v_vendidos
    FROM lote
   WHERE id_evento = p_id_evento;

  SELECT lo.capacidade
    INTO v_capacidade
    FROM evento e
    JOIN local_evento lo ON lo.id_local = e.id_local
   WHERE e.id_evento = p_id_evento;

  IF v_capacidade IS NULL OR v_capacidade = 0 THEN
    RETURN 0;
  END IF;

  RETURN ROUND(v_vendidos * 100 / v_capacidade, 2);
END$$

DELIMITER ;

CREATE VIEW vw_resumo_financeiro_eventos AS
SELECT
  e.id_evento,
  e.titulo                                   AS evento,
  o.nome                                     AS organizador,
  COALESCE(SUM(v.quantidade), 0)             AS ingressos_vendidos,
  COALESCE(SUM(v.quantidade * v.preco_unitario), 0) AS receita_bruta,
  ROUND(COALESCE(SUM(
        v.quantidade * v.preco_unitario
        * (1 - COALESCE(v.taxa_servico / NULLIF(v.valor_total, 0), 0))
  ), 0), 2)                                  AS receita_liquida
FROM evento e
JOIN organizador o ON o.id_organizador = e.id_organizador
LEFT JOIN lote l   ON l.id_evento = e.id_evento
LEFT JOIN (
    SELECT i.id_lote, i.quantidade, i.preco_unitario,
           p.valor_total, p.taxa_servico
      FROM item_pedido i
      JOIN pedido p ON p.id_pedido = i.id_pedido
     WHERE p.status = 'Pago'
) v ON v.id_lote = l.id_lote
GROUP BY e.id_evento, e.titulo, o.nome;

CREATE VIEW vw_detalhe_ingressos_participante AS
SELECT
  pa.id_participante,
  pa.nome            AS participante,
  pa.cpf,
  pa.email,
  pe.id_pedido,
  pe.data_pedido,
  pe.status          AS status_pedido,
  ev.titulo          AS evento,
  ev.data_inicio     AS data_evento,
  lo.nome_lote       AS lote,
  it.quantidade,
  it.preco_unitario,
  it.quantidade * it.preco_unitario AS subtotal
FROM participante pa
JOIN pedido      pe ON pe.id_participante = pa.id_participante
JOIN item_pedido it ON it.id_pedido       = pe.id_pedido
JOIN lote        lo ON lo.id_lote         = it.id_lote
JOIN evento      ev ON ev.id_evento       = lo.id_evento;

DELIMITER $$

-- sp_registrar_item_pedido
-- Valida o pedido, o lote, o prazo de venda e o estoque. Se tudo estiver
-- certo, insere o item (a trigger trg_atualizar_estoque_apos_venda baixa o
-- estoque) e recalcula o valor total e a taxa de serviço do pedido.
-- Se algo estiver errado, dispara um erro customizado (SIGNAL SQLSTATE).
CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_id_pedido  INT,
    IN p_id_lote    INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE v_status_pedido VARCHAR(20);
    DECLARE v_preco         DECIMAL(10,2);
    DECLARE v_disponivel    INT;
    DECLARE v_venda_inicio  DATETIME;
    DECLARE v_venda_fim     DATETIME;
    DECLARE v_status_evento VARCHAR(20);
    DECLARE v_novo_total    DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inválida.';
    END IF;

    START TRANSACTION;

    SELECT status INTO v_status_pedido
      FROM pedido
     WHERE id_pedido = p_id_pedido
       FOR UPDATE;

    IF v_status_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado.';
    END IF;

    IF v_status_pedido <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Só é possível adicionar itens a pedidos pendentes.';
    END IF;

    SELECT l.preco_unitario, l.qtd_disponivel, l.venda_inicio, l.venda_fim, e.status
      INTO v_preco, v_disponivel, v_venda_inicio, v_venda_fim, v_status_evento
      FROM lote l
      JOIN evento e ON e.id_evento = l.id_evento
     WHERE l.id_lote = p_id_lote
       FOR UPDATE;

    IF v_preco IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lote não encontrado.';
    END IF;

    IF v_status_evento IN ('CANCELADO', 'ENCERRADO') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O evento deste lote está cancelado ou encerrado.';
    END IF;

    IF NOW() < v_venda_inicio OR NOW() > v_venda_fim THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lote fora do prazo de venda.';
    END IF;

    IF v_disponivel < p_quantidade THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade indisponível no lote.';
    END IF;

    INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario)
    VALUES (p_id_pedido, p_id_lote, p_quantidade, v_preco);

    -- recalcula o total do pedido a partir dos itens e aplica a taxa
    SELECT COALESCE(SUM(quantidade * preco_unitario), 0) INTO v_novo_total
      FROM item_pedido
     WHERE id_pedido = p_id_pedido;

    UPDATE pedido
       SET valor_total  = v_novo_total,
           taxa_servico = fn_calcular_taxa_servico(v_novo_total)
     WHERE id_pedido = p_id_pedido;

    COMMIT;
END$$

CREATE PROCEDURE sp_cancelar_pedido(IN p_id_pedido INT)
BEGIN
  DECLARE v_status_pedido VARCHAR(20);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT status INTO v_status_pedido
    FROM pedido
   WHERE id_pedido = p_id_pedido
     FOR UPDATE;

  IF v_status_pedido IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado.';
  END IF;

  IF v_status_pedido <> 'Pendente' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Apenas pedidos pendentes podem ser cancelados.';
  END IF;

  -- a devolução dos ingressos ao estoque é feita pela trigger
  -- trg_pedido_update (AFTER UPDATE em pedido) ao mudar o status.
  UPDATE pedido SET status = 'Cancelado' WHERE id_pedido = p_id_pedido;

  COMMIT;
END$$

CREATE PROCEDURE sp_pagar_pedido(IN p_id_pedido INT, IN p_metodo VARCHAR(20))
BEGIN
  DECLARE v_status_pedido VARCHAR(20);
  DECLARE v_total         DECIMAL(10,2);
  DECLARE v_taxa          DECIMAL(10,2);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT status, valor_total, taxa_servico
    INTO v_status_pedido, v_total, v_taxa
    FROM pedido
   WHERE id_pedido = p_id_pedido
     FOR UPDATE;

  IF v_status_pedido IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado.';
  END IF;

  IF v_status_pedido <> 'Pendente' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Só pedidos pendentes podem ser pagos.';
  END IF;

  UPDATE pedido SET status = 'Pago' WHERE id_pedido = p_id_pedido;

  INSERT INTO pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado)
  VALUES (p_id_pedido, p_metodo, NOW(), v_total - v_taxa);

  COMMIT;
END$$

DELIMITER ;
