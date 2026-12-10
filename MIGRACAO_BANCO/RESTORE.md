# Guia de Restauração de Dump (`-Fc`) do PostgreSQL 9.1 para PostgreSQL 15

Este guia consolida os comandos e cuidados práticos para restaurar um dump no formato custom (`-Fc`) gerado no **PostgreSQL 9.1** para o **PostgreSQL 15**, com base no levantamento realizado em `sql/crebas.sql`.

---

## 1. Pontos de Atenção Mapeados no `sql/crebas.sql`

1. **Use o `pg_restore` do PostgreSQL 15:**
   - O formato `-Fc` do 9.1 é compatível com o PostgreSQL 15, mas a restauração deve ser executada com o binário `pg_restore` da versão **15** (não do 9.1).
2. **`SET default_with_oids = false;` (erro esperado):**
   - O dump do 9.1 contém `SET default_with_oids = false;` (linha 12065 de `sql/crebas.sql`), parâmetro removido no PostgreSQL 12.
   - **Não utilize `-e` (`--exit-on-error`)** no `pg_restore`: sem `-e`, o PostgreSQL 15 registra o erro no log e continua restaurando todos os demais objetos normalmente.
3. **Mudança no schema `public` (PG 15+):**
   - A partir do PostgreSQL 15, `PUBLIC` não possui mais permissão automática de `CREATE` no schema `public`. Caso alguma rotina/usuário crie objetos em `public` (como `public.amostra` ou extensão `dblink`), garanta os `GRANT`s adequados ou crie previamente como superusuário.
3. **Extensão `dblink` ausente no dump:**
   - As views `gctvw020_unidade_backup` e `gctvw021_empregado` usam `public.dblink(...)` apontando para `pgsql1.proinfo.caixa:5401` (`dbname=posprd01`), mas não existe `CREATE EXTENSION dblink` no dump.
   - É obrigatório criar a extensão no schema `public` do banco de destino **antes** do `pg_restore`.
4. **Large Objects (`oid`) e `bytea`:**
   - A tabela `gcttb156_arquivo_empenho` possui 4 colunas `oid` (`im_empenho_geral`, `im_empenho_siplo`, `im_empenho_agil_contratada`, `im_empenho_agil_distribuicao`).
   - Dumps `-Fc` de banco inteiro incluem *blobs* por padrão; porém, se o dump foi feito filtrando schema (`-n gct`), os *blobs* só estarão presentes se o `pg_dump` tiver sido executado com `-b` (`--blobs`).
   - A tabela `gcttb603_dstrbco_custo_arquivo` possui coluna `bytea` (`im_arquivo_dstrbco_custo`).
5. **Roles e Permissões:**
   - Há 7 *owners* (`gct`, `postgres`, `p626693`, `p755098`, `p933424`, `p972433`, `p995893`) e dezenas de roles em `GRANT`/`REVOKE` (`gct64`, `gct_prd_001`..`011`, `dblink_sigct`, `sdiggctp`, `sgctbp01`, `gct_erp_prd`, `cetec_prod`, etc.).
   - Em ambiente fiel, restaure os globais antes; em testes locais, use `--no-owner --no-acl`.
6. **Funções PL/pgSQL (`check_function_bodies = false`):**
   - O dump desabilita a checagem de corpo das 673 funções durante o `CREATE FUNCTION`. Eventuais incompatibilidades internas só aparecerão em tempo de execução ou via validação pós-restore.

---

## 2. Passo a Passo para Restauração no PostgreSQL 15

### Passo 1 — Conferir o conteúdo do dump (`-Fc`) e a presença de *blobs*

```bash
pg_restore -l seu_dump.dump | head -n 40
pg_restore -l seu_dump.dump | grep -iE "BLOB|LARGE OBJECT"
```

> Se o banco 9.1 possuir registros em `gcttb156_arquivo_empenho` e não aparecerem entradas de `BLOB` / `LARGE OBJECT` acima, gere o dump novamente incluindo `-b` (`--blobs`).

---

### Passo 2 — Exportar e aplicar roles/usuários globais (ambiente fiel)

No servidor/origem (ou a partir do 9.1):

```bash
pg_dumpall -h <HOST_9_1> -U postgres --globals-only > globals.sql
```

Revise o `globals.sql` (removendo comandos legados incompatíveis, se houver) e aplique no PostgreSQL 15:

```bash
psql -h <HOST_PG15> -U postgres -f globals.sql 2> globals_errors.log
```

> **Pular este passo em testes rápidos:** se for apenas um ambiente de teste local sem as roles de produção, pule o Passo 2 e adicione `--no-owner --no-acl` no Passo 4.

---

### Passo 3 — Criar o banco de destino e habilitar `dblink` no PostgreSQL 15

Crie o banco em `UTF8` (compatível com `SET client_encoding = 'UTF8'` do dump) e com `locale` compatível com a origem:

```bash
psql -h <HOST_PG15> -U postgres -c "CREATE DATABASE sigct WITH ENCODING 'UTF8' TEMPLATE template0;"
```

*(Caso precise de `LC_COLLATE`/`LC_CTYPE` específicos, ex.: `pt_BR.UTF-8` ou `C`, informe explicitamente no `CREATE DATABASE`.)*

Instale a extensão `dblink` no schema `public` antes do restore:

```bash
psql -h <HOST_PG15> -U postgres -d sigct -c "CREATE EXTENSION IF NOT EXISTS dblink SCHEMA public;"
```

---

### Passo 4 — Executar o `pg_restore` no PostgreSQL 15

#### Opção A: Ambiente fiel (mantendo owners e permissões)

```bash
pg_restore \
  -h <HOST_PG15> \
  -U postgres \
  -d sigct \
  -j 4 \
  -v \
  seu_dump.dump \
  > restore_stdout.log \
  2> restore_errors.log
```

#### Opção B: Ambiente de teste/homologação rápida (sem roles de produção)

```bash
pg_restore \
  -h <HOST_PG15> \
  -U postgres \
  -d sigct \
  --no-owner \
  --no-acl \
  -j 4 \
  -v \
  seu_dump.dump \
  > restore_stdout.log \
  2> restore_errors.log
```

> **Nota sobre `-j 4` e FKs do dump 9.1:** o dump do 9.1 não registra dependências explícitas entre PK e FK na TOC; ao usar `-j 4` no `post-data`, FKs podem tentar rodar antes das PKs. Para evitar erros de FK em paralelo, prefira restaurar `--section=pre-data --section=data` com `-j 4` e `--section=post-data` sequencialmente (`-j 1`). Ajuste o número de *jobs* conforme os núcleos de CPU disponíveis no servidor PG 15 e não passe `-e` (`--exit-on-error`).

---

## 3. Validações Pós-Restore Obrigatórias

1. **Analisar erros capturados:**
   ```bash
   grep -iE "ERROR:|FATAL:" restore_errors.log | head -n 50
   ```
   Confirme se o único erro esperado é `unrecognized configuration parameter "default_with_oids"` (e eventuais avisos de roles caso não tenham sido criadas).

2. **Atualizar estatísticas do otimizador no PG 15:**
   ```bash
   vacuumdb -h <HOST_PG15> -U postgres -d sigct --analyze-in-stages
   ```

3. **Conferir contagens e integridade básica:**
   ```sql
   -- Contagem de objetos no schema gct
   SELECT relkind, count(*)
   FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'gct'
   GROUP BY relkind
   ORDER BY relkind;

   -- Verificar Large Objects restaurados (se houver)
   SELECT count(*) AS total_lobs FROM pg_largeobject_metadata;
   ```

4. **Verificar Large Objects órfãos (modo simulação, sem apagar):**
   ```bash
   vacuumlo -n -v -h <HOST_PG15> -U postgres sigct
   ```

5. **Testar conectividade das views `dblink`:**
   ```sql
   SELECT * FROM gct.gctvw020_unidade_backup LIMIT 1;
   SELECT * FROM gct.gctvw021_empregado LIMIT 1;
   ```
   *(Valide firewall, DNS para `pgsql1.proinfo.caixa:5401` e credenciais no ambiente de destino.)*

6. **Validar as 673 funções PL/pgSQL:**
   - Como o dump foi gerado com `check_function_bodies = false`, execute uma bateria de testes das rotinas críticas da aplicação (ou utilize a extensão `plpgsql_check`, se disponível no ambiente) para detectar referências ou casts incompatíveis antes da virada.
