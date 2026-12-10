# Conversa: PostgreSQL 9.1, Migração para PostgreSQL 15, Auditoria de `crebas.sql` e Blobs

- **Data:** 07 de dezembro de 2026 (atualizado em 09 de dezembro de 2026 para **PostgreSQL 15**)
- **Tema:** História e evolução do PostgreSQL 9.1, upgrade para **PostgreSQL 15**, `pg_upgrade`, restauração de *dumps*, análise de `crebas.sql` (incluindo *blobs*) e preparação de projeto no VS Code / Antigravity.

---

## 1. História e importância do PostgreSQL 9.1

- Lançado em **setembro de 2011**, após a série 9.0 (que introduziu replicação *streaming* e *Hot Standby*).
- **Destaques técnicos:**
  - **Replicação síncrona:** confirmação em réplica antes de retornar sucesso ao cliente, reduzindo risco de perda de dados em *failover*.
  - **Foreign Data Wrappers (`FDW`):** base para consultas a fontes externas via padrão SQL/MED.
  - **Unlogged Tables:** tabelas sem gravação no `WAL` para cargas temporárias/descartáveis (truncadas após queda abrupta).
  - **Segurança e localização:** controle de acesso mais refinado e suporte a *collations* (`COLLATE`) e expressões regulares.

---

## 2. Comparação: PostgreSQL 9.1 vs. PostgreSQL 15

| Pilar | PostgreSQL 9.1 (2011) | PostgreSQL 15 (2022) |
| :--- | :--- | :--- |
| **Replicação** | Replicação física (*streaming* / *Hot Standby*) e estreia da síncrona; sem replicação lógica nativa. | Replicação física madura + **replicação lógica nativa** com filtragem de linhas e colunas, e melhores ferramentas de *failover*/observabilidade. |
| **Desempenho** | Foco em *unlogged tables* e ajuste clássico; execução tipicamente *single-process* e E/S síncrona tradicional. | Paralelismo em consultas/índices, particionamento declarativo, ordenação otimizada, compressão `lz4` em TOAST/WAL e *VACUUM* mais leve. |
| **Extensibilidade** | Estreia dos `FDW` e base tradicional de extensões/tipos. | Ecossistema amplo (`postgres_fdw`, busca vetorial/IA, séries temporais, geoprocessamento), comando `MERGE`, SQL/JSON e segurança reforçada no schema `public`. |

---

## 3. Upgrade de versão principal e `pg_upgrade`

- **Estratégias:**
  - `pg_upgrade` (com `--link` ou `--clone`): menor janela de indisponibilidade sem copiar todos os arquivos de dados novamente; exige *snapshot*/*backup* físico prévio e não permite *downgrade* trivial após escrita no novo cluster.
  - **Replicação lógica:** permite *cutover* com baixo *downtime*, exigindo sincronização de sequências, atenção a DDL e tratamento de objetos não replicados automaticamente.
- **Sequência prática com `pg_upgrade`:**
  1. Validar espaço em disco, extensões, transações preparadas (`pg_prepared_xacts`) e rodar `VACUUM ANALYZE`.
  2. Fazer *snapshot*/*backup* físico e parar os serviços do PostgreSQL.
  3. Inicializar o novo cluster (`initdb`) com *encoding*, *locale* e configurações compatíveis.
  4. Rodar `pg_upgrade --check`.
  5. Executar o `pg_upgrade` (com `--link` apenas após *snapshot*/*backup* garantido).
  6. Iniciar o novo cluster e rodar `analyze_new_cluster.sh` (ou `vacuumdb --all --analyze-in-stages`).
  7. Validar bancos, tabelas, *grants*, *logs* e manter plano de *rollback* antes de rodar `delete_old_cluster.sh`.

---

## 4. Restauração de *dump* 9.1 em PostgreSQL 15

- Possível com `pg_restore` (`-Fc`/`-Fd`) ou `psql` (`.sql`), mas exige atenção a erros registrados em `restore_errors.log`.
- **Erros comuns e correções:**
  - `permission denied for schema public` (PG 15+ removeu `CREATE` automático de `PUBLIC` no `public`): conceder `GRANT CREATE, USAGE ON SCHEMA public TO ...` conforme política.
  - Tipos legados removidos (`abstime`, `reltime`, `tinterval`, removidos no PG 12): ajustar tipos/conversões ou filtrar com `pg_restore -l` (`> toc.list`) e `pg_restore -L toc.list`.
  - Extensões ausentes ou com versão antiga: instalar pacotes correspondentes no destino ou ajustar criação da extensão.
  - *Roles* ausentes: criar *roles* antes ou avaliar `--no-owner`.
  - Conflitos de *encoding*/*locale* e dados legados em índices únicos/FKs.

---

## 5. Auditoria de `crebas.sql`, catálogo, `EXPLAIN` e *blobs*

- **O que auditar em `crebas.sql` (`pg_dump --schema-only`):** compatibilidade de versão, integridade (PKs, FKs, `NOT NULL`, `ON DELETE CASCADE`), índices (FKs sem índice, índices duplicados ou sobrepostos), permissões/`OWNER TO`, funções PL/pgSQL e *triggers*.
- **Consultas e validação:**
  - Listar funções PL/pgSQL via `pg_proc`, `pg_namespace`, `pg_language` e `pg_get_functiondef()`.
  - Encontrar FKs sem índice comparando `pg_constraint` (`conkey`) com `pg_index` (`indkey`, `indisvalid`, `indisready`).
  - Cruzar `pg_stat_user_indexes` com `pg_stat_user_tables` e `pg_stat_database` (`stats_reset`), validando planos com `EXPLAIN (ANALYZE, BUFFERS)`.
- **Atenção especial a *blobs*:**
  - **Colunas `bytea`:** analisar impacto de TOAST, tempo de *dump/restore*, `bytea_output` e compressão (`pglz` / `lz4`).
  - **Large Objects (`oid` / `lo` / `pg_largeobject` / `lo_manage`):** verificar extensão `lo`, permissões (`lo_compat_privileges` / `GRANT ... ON LARGE OBJECT`), limpeza de órfãos (`vacuumlo -n`) e uso de `--blobs` (`-b`) em *dumps* parciais.

---

## 6. Decisão de versão: PostgreSQL 15 e início no VS Code / Antigravity

- **PostgreSQL 15 (versão definida):** suporte da comunidade até **novembro de 2027**, trazendo paralelismo, particionamento declarativo, comando `MERGE`, filtragem em replicação lógica, compressão `lz4` em TOAST e restrição de `CREATE` no schema `public` para `PUBLIC`.
- **Estrutura inicial sugerida no VS Code:** `src/models.py`, `src/parser_ddl.py`, `src/rules_compat.py`, `src/rules_model_idx.py`, `src/rules_routines.py`, `src/rules_blobs.py`, `src/reporter.py`, `src/cli.py` e `tests/test_rules.py`, gerando `auditoria.json` e `relatorio.md`.