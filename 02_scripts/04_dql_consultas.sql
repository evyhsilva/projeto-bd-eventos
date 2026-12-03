USE plataforma_eventos;

/*
 CONSULTA 1 – INNER JOIN com 3 tabelas
 Objetivo: apresentar as informações completas de cada evento
 (categoria, organizador, local, cidade e capacidade), em ordem de data.
*/
SELECT
    e.titulo AS evento,
    e.categoria,
    o.nome AS organizador,
    l.nome AS local_evento,
    l.cidade,
    l.capacidade
FROM evento e
INNER JOIN organizador o
    ON e.id_organizador = o.id_organizador
INNER JOIN local_evento l
    ON e.id_local = l.id_local
ORDER BY e.data_inicio;


/*
 CONSULTA 2 – LEFT JOIN para registros sem correspondência
 Objetivo: identificar os lotes que ainda não tiveram nenhum ingresso
 vendido (lotes sem nenhum item de pedido), mostrando o evento de cada um.
*/
SELECT
    e.id_evento,
    e.titulo AS evento,
    e.data_inicio,
    l.id_lote,
    l.nome_lote AS lote
FROM evento e
INNER JOIN lote l
    ON e.id_evento = l.id_evento
LEFT JOIN item_pedido ip
    ON l.id_lote = ip.id_lote
WHERE ip.id_item IS NULL
ORDER BY e.data_inicio, l.id_lote;


/*
 CONSULTA 3 – Agregação (COUNT, SUM, AVG) com GROUP BY
 Objetivo: analisar o desempenho de cada evento, exibindo a quantidade
 de ingressos vendidos, o valor arrecadado e o preço médio dos ingressos,
 considerando apenas pedidos pagos.
*/
SELECT
    e.id_evento,
    e.titulo AS evento,
    COUNT(DISTINCT p.id_pedido)              AS qtd_pedidos_pagos,
    SUM(ip.quantidade)                       AS ingressos_vendidos,
    SUM(ip.quantidade * ip.preco_unitario)   AS valor_arrecadado,
    ROUND(AVG(ip.preco_unitario), 2)         AS preco_medio_ingresso
FROM evento e
INNER JOIN lote l
    ON e.id_evento = l.id_evento
INNER JOIN item_pedido ip
    ON l.id_lote = ip.id_lote
INNER JOIN pedido p
    ON ip.id_pedido = p.id_pedido
WHERE p.status = 'Pago'
GROUP BY e.id_evento, e.titulo
ORDER BY valor_arrecadado DESC;


/*
 CONSULTA 4 – Agregação por participante
 Objetivo: identificar o perfil de compra dos participantes: quantos
 pedidos pagos cada um fez, o valor total gasto e o valor médio por pedido.
*/
SELECT
    pa.nome AS participante,
    COUNT(p.id_pedido) AS total_pedidos,
    SUM(p.valor_total) AS valor_total_pedidos,
    ROUND(AVG(p.valor_total), 2) AS valor_medio_pedidos
FROM participante pa
INNER JOIN pedido p
    ON pa.id_participante = p.id_participante
WHERE p.status = 'Pago'
GROUP BY pa.id_participante, pa.nome
ORDER BY valor_total_pedidos DESC;


/*
 CONSULTA 5 – ORDER BY + filtro de data + Function
 Objetivo: listar os pedidos feitos entre 01/11/2026 e 21/11/2026, do mais
 recente para o mais antigo, com o participante, o lote comprado e o
 estoque atual de cada lote, obtido pela função fn_verificar_estoque_critico.
*/
SELECT
    pa.nome AS participante,
    p.data_pedido,
    p.status,
    p.valor_total,
    l.nome_lote,
    fn_verificar_estoque_critico(l.id_lote) AS estoque_disponivel
FROM pedido p
INNER JOIN participante pa
    ON p.id_participante = pa.id_participante
INNER JOIN item_pedido ip
    ON p.id_pedido = ip.id_pedido
INNER JOIN lote l
    ON ip.id_lote = l.id_lote
WHERE p.data_pedido >= '2026-11-01'
  AND p.data_pedido <  '2026-11-22'
ORDER BY p.data_pedido DESC;
