#!/bin/bash
set -u

filename="${1:-}"
dbsource="sigctdb"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/setenv_pg18.sh"

create_role_if_missing() {
  local role_name="$1"
  local extra_sql="${2:-}"
  cat <<EOF
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$role_name') THEN
    CREATE ROLE $role_name $extra_sql;
  END IF;
END
\$\$;
EOF
}

importar() {
  local dbtarget="${2:-}"

  if [ -z "$filename" ]; then
    echo "Informe o nome do arquivo"
    exit 1
  fi

  if [ -z "$dbtarget" ]; then
    echo "Informe o nome do banco destino, sigctprd, por exemplo"
    exit 1
  fi

  if [ ! -f "$filename" ]; then
    echo "Arquivo invalido: $filename"
    exit 1
  fi

  echo "Importando '$filename' para '$dbtarget' (via '$dbsource') no PostgreSQL 18..."

  # 1. Encerrar conexoes ativas (PG 9.2+ / PG 18 usa apenas 'pid', sem 'procpid')
  cat <<EOF > /tmp/psql_kill_connections.sql
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE pid <> pg_backend_pid()
  AND datname IN ('$dbtarget', '$dbsource');
EOF

  # 2. Criar roles de forma idempotente (inclui owners p626693, p755098, p933424, p995893 presentes no crebas.sql)
  {
    for u in gct_prd_001 gct_prod_002 p935321 gct f922063 f724216 f663441 f908664 f636419 f638901; do
      create_role_if_missing "$u" "WITH LOGIN SUPERUSER PASSWORD 'gct'"
    done

    for r in \
      p626693 p755098 p933424 p972433 p995893 \
      c076792 c129871 c141931 cetec_prod dblink_sigct gct64 gct_erp_prd \
      gct_prd_002 gct_prd_003 gct_prd_004 gct_prd_005 gct_prd_006 gct_prd_007 \
      gct_prd_008 gct_prd_009 gct_prd_00_teste gct_prd_010 gct_prd_011 \
      nop_prd_001 sdiggctp sgctbp01 spcldcp1; do
      create_role_if_missing "$r"
    done
  } > /tmp/users.sql

  # 3. Recriar banco temporario e instalar dblink + public.amostra DENTRO de $dbsource (\c $dbsource)
  cat <<EOF > /tmp/crebas.sql
DROP DATABASE IF EXISTS $dbsource;
CREATE DATABASE $dbsource WITH ENCODING 'UTF8' TEMPLATE template0;
ALTER DATABASE $dbsource OWNER TO gct;
GRANT ALL PRIVILEGES ON DATABASE $dbsource TO gct;

\c $dbsource
CREATE EXTENSION IF NOT EXISTS dblink SCHEMA public;

DROP TYPE IF EXISTS public.amostra;
CREATE TYPE public.amostra AS (
	no_contrato text,
	no_tipo_grupo text,
	co_demanda text,
	co_ordem_servico text,
	co_entrega text,
	dh_prevista_entrega date,
	dh_efetiva_entrega date,
	p_no_tipo_agrupador text,
	p_sg_tipo_indicador text
);
EOF

  # 4. Ajustar owners dos schemas (com verificacao se relsigct existe)
  cat <<EOF > /tmp/owners.sql
\c $dbsource
ALTER SCHEMA gct OWNER TO gct;
GRANT ALL PRIVILEGES ON SCHEMA gct TO gct;

DO \$\$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'relsigct') THEN
    EXECUTE 'ALTER SCHEMA relsigct OWNER TO gct';
    EXECUTE 'GRANT ALL PRIVILEGES ON SCHEMA relsigct TO gct';
  END IF;
END
\$\$;
EOF

  # 5. Renomear banco para o destino final
  cat <<EOF > /tmp/rename.sql
DROP DATABASE IF EXISTS $dbtarget;
ALTER DATABASE $dbsource RENAME TO $dbtarget;
COMMENT ON DATABASE $dbtarget IS 'DUMP FILE: $filename [$(date '+%Y-%m-%d %H:%M')]';
EOF

  $psql -d postgres -f /tmp/psql_kill_connections.sql
  $psql -d postgres -f /tmp/users.sql
  $psql -d postgres -f /tmp/crebas.sql

  # 6. Restaurar dump -Fc (sem -e para nao abortar em SET default_with_oids = false)
  # Mantem BLOBs (Large Objects usados em gcttb156_arquivo_empenho).
  if [ "$dbtarget" == "gctschema" ]; then
    $pg_restore_schema -d "$dbsource" "$filename" \
      > >(tee restore_stdout.log) 2> >(tee restore_errors.log >&2)
  else
    $pg_restore -d "$dbsource" "$filename" \
      > >(tee restore_stdout.log) 2> >(tee restore_errors.log >&2)
  fi

  # 7. RELSIGCT (somente schema, se o arquivo existir no diretorio)
  if [ -f "RELSIGCT_PRD_13032017.backup" ]; then
    $pg_restore_schema -d "$dbsource" "RELSIGCT_PRD_13032017.backup" \
      > >(tee -a restore_stdout.log) 2> >(tee -a restore_errors.log >&2)
  fi

  $psql -d postgres -f /tmp/owners.sql
  $psql -d postgres -f /tmp/rename.sql

  # 8. Pos-scripts (se existirem)
  if [ -f "post-scripts.sql" ]; then
    $psql -d "$dbtarget" -f post-scripts.sql \
      > >(tee -a restore_stdout.log) 2> >(tee -a restore_errors.log >&2)
  fi

  # Nota PG 18: to_json() ja e nativa no pg_catalog desde o PG 9.3.
  # Nao aplicar to_json_function.sql para evitar conflito/ambiguidade.
  # if [ -f "to_json_function.sql" ]; then
  #   $psql -d "$dbtarget" -f to_json_function.sql
  # fi

  # 9. Atualizar estatisticas no PG 18
  $vacuumdb --analyze-in-stages -d "$dbtarget"

  sleep 1
  echo "Restauracao concluida. Resumo de erros em restore_errors.log:"
  grep -iE "ERROR:|FATAL:" restore_errors.log | head -n 20 || true
}

if [ $# -lt 2 ]; then
  echo "Uso: $0 <arquivo_dump.backup> <banco_destino> [banco_destino_2 ...]"
  exit 1
fi

for ((i = 2; i <= $#; i++)); do
  importar "$filename" "${!i}"
  date "+%Y-%m-%d %H:%M"
done
