# Plataforma de Eventos – Banco de Dados (MySQL)

Projeto da disciplina de Banco de Dados – Engenharia de Software, Universidade de Mogi das Cruzes (2026).

**Integrantes:** Evellyn Ferreira da Silva, Isabelly Sabino de Farias e Maria Alice Leme Amorim

## Sobre o projeto

Banco de dados de uma plataforma de venda de ingressos para eventos. Um organizador cadastra um evento, que acontece em um local e tem um ou mais lotes de ingressos. O participante faz um pedido, escolhe os lotes, paga, e o sistema registra o pagamento. Toda alteração de preço de um lote fica guardada em um histórico de auditoria.

## Estrutura do repositório

```
projeto-bd-eventos/
├── README.md
├── 01_modelagem/
│   ├── 01_descricao_projeto.pdf        # documentação completa do projeto
│   ├── 02_mer_conceitual.png           # MER (modelo conceitual)
│   ├── 03_modelo_logico.png            # modelo lógico (tabelas, PK e FK)
│   └── 04_der_plataforma_eventos.drawio # arquivo editável do diagrama (draw.io)
└── 02_scripts/
    ├── 01_ddl_estrutura.sql   # banco, tabelas, constraints e índices
    ├── 02_objetos_prog.sql    # triggers, functions, views e procedures
    ├── 03_dml_carga.sql       # dados de exemplo
    └── 04_dql_consultas.sql   # consultas de análise
```

## Modelo

| MER (conceitual) | Modelo lógico |
|---|---|
| ![MER](01_modelagem/02_mer_conceitual.png) | ![Modelo lógico](01_modelagem/03_modelo_logico.png) |

**Tabelas:** `organizador`, `local_evento`, `evento`, `lote`, `participante`, `pedido`, `item_pedido`, `pagamento` e `log_alteracao_preco`.

## Objetos programáveis

- **Triggers:** `trg_lote_insert`, `trg_update_lotes` (barram lotes acima da capacidade do local), `trg_atualizar_estoque_apos_venda` (baixa o estoque), `trg_pedido_update` (devolve ingressos ao cancelar/estornar) e `trg_auditoria_preco_lote` (registra mudanças de preço).
- **Functions:** `fn_verificar_estoque_critico`, `fn_calcular_taxa_servico` e `fn_lotacao_percentual_evento`.
- **Views:** `vw_resumo_financeiro_eventos` e `vw_detalhe_ingressos_participante`.
- **Procedures:** `sp_registrar_item_pedido`, `sp_cancelar_pedido` e `sp_pagar_pedido`.

## Como executar

Requer **MySQL 8**. Execute os scripts da pasta `02_scripts` **nesta ordem**:

1. `01_ddl_estrutura.sql` – cria o banco `plataforma_eventos` e as tabelas;
2. `02_objetos_prog.sql` – cria triggers, functions, views e procedures (antes da carga, para as triggers já validarem os dados);
3. `03_dml_carga.sql` – insere os dados de exemplo;
4. `04_dql_consultas.sql` – executa as consultas de análise.

O script `01` começa com `DROP DATABASE IF EXISTS`, então dá para rodar tudo de novo do zero quantas vezes for preciso.
