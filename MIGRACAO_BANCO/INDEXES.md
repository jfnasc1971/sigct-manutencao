# Auditoria de Índices — Tamanho, Uso em PRD e Redundâncias

## 1. Como verificar tamanho e índices nunca usados

> **Importante:** Para saber quais índices nunca foram usados (`idx_scan = 0`), a consulta precisa ser executada no **banco de PRD** (o `pg_dump`/`pg_restore` não exporta estatísticas de uso; em bancos restaurados os contadores começam em `0`).
> As queries abaixo leem apenas visões de estatísticas em memória e metadados, são 100% somente leitura e não geram *lock* nas tabelas.

### 1.1. Conferir desde quando as estatísticas estão acumulando

```sql
SELECT datname, stats_reset
FROM pg_stat_database
WHERE datname = current_database();
```

### 1.2. Índices nunca usados (`idx_scan = 0`) com tamanho (compatível PG 9.1 e PG 15)

```sql
SELECT
    s.schemaname,
    s.relname AS tabela,
    s.indexrelname AS indice,
    pg_size_pretty(pg_relation_size(s.indexrelid)) AS tamanho_indice,
    pg_relation_size(s.indexrelid) AS tamanho_bytes,
    s.idx_scan,
    s.idx_tup_read,
    s.idx_tup_fetch,
    i.indisunique AS is_unique,
    i.indisprimary AS is_primary
FROM pg_stat_user_indexes s
JOIN pg_index i ON i.indexrelid = s.indexrelid
WHERE s.schemaname = 'gct'
  AND s.idx_scan = 0
  AND NOT i.indisprimary
  AND NOT i.indisunique
ORDER BY pg_relation_size(s.indexrelid) DESC;
```

> **Regra de ouro:** **nunca** remova índices com `indisprimary = true` ou `indisunique = true` mesmo que `idx_scan = 0`, pois eles garantem unicidade e integridade referencial (FKs).

### 1.3. Listar todos os índices ordenados por tamanho (pode rodar no restore com dados)

```sql
SELECT
    s.schemaname,
    s.relname AS tabela,
    s.indexrelname AS indice,
    pg_size_pretty(pg_relation_size(s.indexrelid)) AS tamanho_indice,
    pg_relation_size(s.indexrelid) AS tamanho_bytes,
    s.idx_scan,
    i.indisunique AS is_unique,
    i.indisprimary AS is_primary
FROM pg_stat_user_indexes s
JOIN pg_index i ON i.indexrelid = s.indexrelid
WHERE s.schemaname = 'gct'
ORDER BY pg_relation_size(s.indexrelid) DESC;
```

---

## 2. Redundâncias já identificadas no `sql/crebas.sql` (sem depender de PRD)

### 2.1. Índices duplicados exatos (`14` pares)

| Tabela | Índice 1 | Índice 2 / PK | Colunas |
| :--- | :--- | :--- | :--- |
| `gcttb010_contrato` | `ix_gcttb010_01` | `PK` | `nu_contrato` |
| `gcttb037_empregado_caixa` | `ix_gcttb037_1` | `PK` | `nu_matricula` |
| `gcttb057_valor_faixa` | `ix_gcttb057_1` | `PK` | `nu_tipo_faixa, qt_inicio_faixa, qt_final_faixa` |
| `gcttb076_acao_perfil` | `ix_gcttb076_1` | `PK` | `nu_acao_perfil` |
| `gcttb100_termo` | `ix_gcttb100_15` | `ix_gcttb100_18` | `nu_tipo_termo` |
| `gcttb119_amostra_entrega_indicador` | `ix_gcttb119_5` | `PK` | `nu_fatura_impactada, nu_entrega, nu_sistema_intgo` |
| `gcttb155_entidade_afetada` | `ix_gcttb155_1` | `PK` | `nu_entidade_afetada` |
| `gcttb170_termo_equipe` | `ix_gcttb170_6` | `ix_gcttb170_7` | `nu_tipo_termo, nu_situacao_termo, nu_equipe` |
| `gcttb175_amostra_equipe` | `idx_gcttb175_1` | `idx_gcttb175_2` | `nu_fatura_amostra, nu_equipe, coalesce(nu_ajuste, 0)` |
| `gcttb312_amostra_qtd_cntrtcao` | `ix_gcttb312_1` | `PK` | `nu_amostra` |
| `gcttb313_amostra_frmnta_sprte` | `ix_gcttb313_1` | `PK` | `nu_amostra` |
| `gcttb314_amostra_ctgra_srvco` | `ix_gcttb314_1` | `PK` | `nu_amostra` |
| `gcttb316_amostra_grpo_frmnta_sprte` | `ix_gcttb316_1` | `PK` | `nu_amostra` |
| `gcttb317_amostra_frmnta_sprte_eqpe` | `ix_gcttb317_1` | `PK` | `nu_amostra` |

*(11 deles duplicam exatamente a própria `PK` e os outros 3 duplicam outro índice idêntico.)*

---

### 2.2. Índices sobrepostos por prefixo (`26` pares candidatos a revisão)

| Tabela | Índice A | Índice B / PK |
| :--- | :--- | :--- |
| `gcttb004_area_sistema` | `ix_gcttb004_1` (`nu_area_interna`) | `PK` (`nu_area_interna, nu_modulo, nu_sistema`) |
| `gcttb026_entrega` | `ix_gcttb026_2` (`nu_entrega, nu_ordem_servico, nu_situacao_entrega`) | `PK` (`nu_entrega`) |
| `gcttb067_solicita_altera_preco` | `ix_gcttb067_1` (`nu_entrega`) | `PK` (`nu_entrega, ts_solicitacao_alteracao`) |
| `gcttb086_retorno` | `idx_gcttb086_retorno_2` (`nu_equipe`) | `idx_gcttb086_retorno_3` (`nu_equipe, nu_tipo_servico, nu_solicitacao`) |
| `gcttb086_solicitacao_equipe` | `idx_gcttb086_2` (`nu_equipe`) | `idx_gcttb086_3` (`nu_equipe, nu_tipo_servico, nu_solicitacao`) |
| `gcttb087_equipe` | `ix_gcttb087_01` (`nu_contrato, nu_situacao_equipe`) | `ix_gcttb087_02` (`nu_contrato`) |
| `gcttb100_termo` | `idx_gcttb100_01` (`nu_situacao_termo, nu_fatura_paga, nu_contrato`) | `ix_gcttb100_19` (`nu_situacao_termo`) |
| `gcttb101_solicitacao_termo` | `ix_gcttb101_2` (`nu_termo, nu_solicitacao`) | `PK` (`nu_termo, nu_solicitacao, nu_tipo_quantidade`) |
| `gcttb102_fatura` | `idx_gcttb102_5` (`nu_faturamento, co_sitio, dt_inicio_fatura, dt_final_fatura`) | `ix_gcttb102_2` (`nu_faturamento`) |
| `gcttb102_fatura` | `ix_gcttb102_4` (`nu_fatura, dt_final_fatura, dt_inicio_fatura`) | `PK` (`nu_fatura`) |
| `gcttb111_ajuste` | `ix_gcttb111_01` (`nu_ordem_servico`) | `ix_gcttb111_02` (`nu_ordem_servico, dh_execucao_ajuste`) |
| `gcttb111_ajuste` | `ix_gcttb111_01` (`nu_ordem_servico`) | `ix_gcttb111_03` (`nu_ordem_servico, co_motivo_ajuste`) |
| `gcttb119_amostra_entrega_indicador` | `ix_gcttb119_1` (`nu_fatura_impactada`) | `ix_gcttb119_5` (`nu_fatura_impactada, nu_entrega, nu_sistema_intgo`) |
| `gcttb119_amostra_entrega_indicador` | `ix_gcttb119_1` (`nu_fatura_impactada`) | `PK` (`nu_fatura_impactada, nu_entrega, nu_sistema_intgo`) |
| `gcttb170_termo_equipe` | `ix_gcttb170_10` (`nu_ajuste, nu_tipo_termo, nu_situacao_termo, nu_equipe`) | `ix_gcttb170_2` (`nu_ajuste`) |
| `gcttb170_termo_equipe` | `ix_gcttb170_4` (`nu_fatura_paga`) | `ix_gcttb170_8` (`nu_fatura_paga, nu_tipo_termo, nu_situacao_pagamento, nu_situacao_termo, nu_contrato`) |
| `gcttb177_amostra_solicitacao_equipe` | `idx_gcttb177_1` (`nu_amostra, nu_fatura_amostra, nu_solicitacao_equipe, ...`) | `PK` (`nu_amostra`) |
| `gcttb178_amostra_solicitacao` | `ix_gcttb178_3` (`nu_ajuste`) | `ix_gcttb178_4` (`nu_ajuste, nu_solicitacao, dh_efetiva...`) |
| `gcttb178_amostra_solicitacao` | `ix_gcttb178_3` (`nu_ajuste`) | `ix_gcttb178_6` (`nu_ajuste, dt_prevista_entrega, nu_solicitacao`) |
| `gcttb186_termo_ajuste_equipe` | `ix_gcttb186_2` (`nu_termo_equipe_original`) | `ix_gcttb186_4` (`nu_termo_equipe_original, nu_equipe`) |
| `gcttb203_amostra_externa` | `ix_amostra_externa_1` (`co_amostra_externa`) | `PK` (`co_amostra_externa, nu_entidade_origem, dt_final_fatura`) |
| `gcttb209_amostra_entrega_extna` | `ix_amostra_entrega_extna_1` (`co_amostra_externa`) | `PK` (`co_amostra_externa, dt_final_fatura`) |
| `gcttb215_amsta_extna_prlnr` | `ix_amsta_extna_prlnr_1` (`co_amostra_externa_prlnr`) | `PK` (`co_amostra_externa_prlnr, nu_entidade_origem_prlnr, ts_registro_amostra_prlnr`) |
| `gcttb216_rejeicao_rtc` | `ix_gcttb216_1` (`co_rtc`) | `PK` (`co_rtc, ts_modificacao`) |
| `gcttb217_pendencia_rtc` | `ix_gcttb217_1` (`co_rtc`) | `PK` (`co_rtc, ts_inicio_pendencia, ts_final_pendencia`) |
| `gcttb218_carga_rtc` | `ix_gcttb218_1` (`nu_contrato`) | `ix_gcttb218_3` (`nu_contrato, nu_area_interna`) |

---

### 2.3. Observação sobre FKs sem índice
- No `sql/crebas.sql`, das **622 FKs**, **439 não possuem índice** cobrindo suas colunas — ponto a considerar caso ocorra lentidão em `DELETE`/`UPDATE` nas tabelas pai ou em `JOIN`s pelas colunas de FK.
