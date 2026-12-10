# TODO — Migração PostgreSQL 9.1 → PostgreSQL 15

## Frente Aplicação Java / JDBC

- [ ] **Corrigir concatenação de queries SQL sem espaço após `?` (`trailing junk after parameter`)**
  - **Problema:** Parâmetros JDBC colados em palavras-chave ou identificadores (ex.: `= ?where`, `= ?ORDER`) são má prática de concatenação que passava no PG 9.1, mas deve ser corrigida com espaço após `?` para evitar falhas de parser (`PSQLException: ERROR: trailing junk after parameter at or near "$2ORDER"`):
  - **Exemplo típico no Java:**
    ```java
    // Errado (gera "... = $2where ")
    sb.append("     inner join gct.gcttb102_fatura f on f.nu_fatura = ?");
    sb.append("where ");

    // Correto (espaço após ?)
    sb.append("     inner join gct.gcttb102_fatura f on f.nu_fatura = ? ");
    sb.append("where ");
    ```
  - **Comando para varrer o repositório Java em busca de outros casos:**
    ```bash
    rg -n -U '\?"\s*\);\s*\n\s*\w+\.append\("[A-Za-z]' src/
    ```

- [ ] **Atualizar JDBC Driver (`pgjdbc`) para a série 42.7.x**
  - O stack trace atual (`QueryExecutorImpl.java:2553`) indica driver da linha `42.2.x`; atualizar para `42.7.x` para suporte completo ao PostgreSQL 15 (`SCRAM-SHA-256`, metadados e protocolo).

---

## Frente Banco de Dados / Performance (PostgreSQL 15)

- [ ] **Executar `VACUUM ANALYZE;` após o `pg_restore`**
  - Não há necessidade de `REINDEX` após `pg_restore` (os índices já são criados do zero).
  - `vacuumdb --analyze-in-stages` executa apenas `ANALYZE` e não atualiza o *visibility map*; rodar `VACUUM ANALYZE;` grava *hint bits* e habilita *Index-Only Scan*.

- [ ] **Avaliar desativar `jit` (`jit = off`)**
  - O JIT vem habilitado por padrão desde o PG 12 (não existia no 9.1) e pode adicionar *overhead* de compilação em queries com muitos `JOIN`s/views.
  - Testar na sessão (`SET jit = off;`) ou por banco: `ALTER DATABASE <banco> SET jit = off;`.

- [ ] **Ajustar parâmetros do `postgresql.conf` na instância PG 15**
  - Conferir e calibrar parâmetros que vêm conservadores de fábrica (`shared_buffers`, `work_mem`, `effective_cache_size`, `random_page_cost` → `1.1` para SSD/NVMe em vez de `4.0`).
  - Checar valores atuais com:
    ```sql
    SHOW shared_buffers;
    SHOW work_mem;
    SHOW effective_cache_size;
    SHOW random_page_cost;
    SHOW jit;
    ```

- [ ] **Investigar queries lentas e chamadas `dblink`**
  - Usar `EXPLAIN (ANALYZE, BUFFERS)` nas consultas com maior latência.
  - Verificar se a lentidão envolve views com `dblink` (`gctvw020_unidade_backup`, `gctvw021_empregado`) apontando para `pgsql1.proinfo.caixa:5401`.

---

## Remoção de `dblink` (Inventário de `sql/crebas.sql`)

- [ ] **Remover as 2 views que utilizam `public.dblink(...)`**
  - Ambas conectam em `host=pgsql1.proinfo.caixa port=5401 dbname=posprd01 user=dblink_sigct`:
    1. **`gct.gctvw020_unidade_backup`** (`sql/crebas.sql` L427118–427151)
       - Consulta remota: `icosm001.ICOTBU24_UNIDADE` + `icosm001.ICOTBU21_TPUNIDADE` (`IC_ULTIMA_SITUACAO = 'AT'`).
    2. **`gct.gctvw021_empregado`** (`sql/crebas.sql` L427157–427186)
       - Consulta remota: `ICO.ICOTBH01_EMPRO_CXA` + `ICO.ICOTBU24_UNIDADE` + `ICO.ICOTBH03_FUNCAO`.

- [ ] **Revisar/remover ou adaptar as 2 views dependentes**
  - **`gct.gctvw033_unidade_custo`** (`sql/crebas.sql` L427357–427358)
  - **`gct.gctvw33_unidade_custo`** (`sql/crebas.sql` L427757–427758)

- [ ] **Limpeza pós-remoção**
  - Remover `CREATE EXTENSION IF NOT EXISTS dblink SCHEMA public;` do fluxo de criação/restore (`RESTORE.md` / script de importação) e `DROP EXTENSION IF EXISTS dblink;` no banco destino.
  - Avaliar remoção da role `dblink_sigct` após confirmar que não há mais dependências ou `GRANT`s necessários.

---

## Otimização Posterior — 439 FKs sem Índice (`sql/crebas.sql`)

- [ ] **Priorizar criação de índices apenas nas FKs de alto impacto (não criar todos os 439)**
  - **Contexto:** Das 622 FKs do schema `gct`, 439 não possuem índice cobrindo suas colunas na tabela filha (o PostgreSQL não cria índice automático em FKs).
  - **Impacto:** `DELETE`/`UPDATE` na tabela pai força *Seq Scan* na tabela filha; `JOIN`s filtrados pela FK também podem perder *Index Scan*.
  - **Critério de priorização (quando retomarmos):**
    - Cruzar no banco com dados as FKs sem índice com **tabelas grandes** (`pg_total_relation_size` / `n_live_tup`) e **alto `seq_scan`** (`pg_stat_user_tables`).
    - Focar em tabelas transacionais (faturas, termos, amostras, entregas, movimentos) e ignorar FKs para cadastros estáticos que não sofrem `DELETE`.
