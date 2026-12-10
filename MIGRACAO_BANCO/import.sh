#!/bin/bash
filename="$1";       #nome do arquivo a ser importado
dbsource="sigctdb";

clear

source setenv.sh

importar () {
  
  dbtarget="$2";       # nome do banco apos o restore
  
  if [ -z $filename ];then
    echo 'Informe o nome do arquivo';
    exit
  fi

  if [ -z $dbtarget ];then
    echo 'Informe o nome do banco destino, sigctprd, por exemplo';
    exit
  fi

  if [ ! -f $filename ];then
    echo 'Arquivo invalido!';
    exit
  fi

echo $filename

cat <<EOF > /tmp/psql_kill_connections.sql
SELECT 
    pg_terminate_backend(pid) 
FROM 
    pg_stat_activity 
WHERE 
    -- don't kill my own connection!
    pid <> pg_backend_pid()
    -- don't kill the connections to other databases
    AND datname in('$dbtarget', '$dbsource');

SELECT 
    pg_terminate_backend(procpid) 
FROM 
    pg_stat_activity 
WHERE 
    -- don't kill my own connection!
    procpid <> pg_backend_pid()
    -- don't kill the connections to other databases
    AND datname in('$dbtarget', '$dbsource');

\q
EOF

cat <<EOF > /tmp/users.sql
create user gct_prd_001 with password 'gct';
alter role gct_prd_001 with login;
alter role gct_prd_001 with superuser;

create user gct_prod_002 with password 'gct';
alter role gct_prod_002 with login;
alter role gct_prod_002 with superuser;

create user p935321 with password 'gct';
alter role p935321 with login;
alter role p935321 with superuser;

create user gct with password 'gct';
alter role gct with login;
alter role gct with superuser;

-- JOSE
create user f922063 with password 'gct';
alter role  f922063 with login;
alter role  f922063 with superuser;

-- CRIS
create user f724216 with password 'gct';
alter role  f724216 with login;
alter role  f724216 with superuser;

-- MARCIO
create user f663441 with password 'gct';
alter role  f663441 with login;
alter role  f663441 with superuser;

-- ROGERIO
create user f908664 with password 'gct';
alter role  f908664 with login;
alter role  f908664 with superuser;

-- MATIUZZI
create user f636419 with password 'gct';
alter role  f636419 with login;
alter role  f636419 with superuser;

-- J RAFAEL
create user f638901 with password 'gct';
alter role  f638901 with login;
alter role  f638901 with superuser;

create role p972433;
create role c076792;
create role c129871;
create role c141931;
create role cetec_prod;
create role dblink_sigct;
create role gct64;
create role gct_erp_prd;
create role gct_prd_002;
create role gct_prd_003;
create role gct_prd_004;
create role gct_prd_005;
create role gct_prd_006;
create role gct_prd_007;
create role gct_prd_008;
create role gct_prd_009;
create role gct_prd_00_teste;
create role gct_prd_010;
create role gct_prd_011;
create role nop_prd_001;
create role sdiggctp;
create role sgctbp01;
create role spcldcp1;

\q
EOF

cat <<EOF > /tmp/crebas.sql
drop database if exists $dbsource;

create database $dbsource;
ALTER DATABASE $dbsource OWNER TO gct;
grant all privileges on database $dbsource to gct;

drop extension dblink;
create extension dblink;

DROP TYPE IF EXISTS amostra;

CREATE TYPE amostra AS (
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

\q
EOF

cat <<EOF > /tmp/owners.sql
\c $dbsource;

ALTER SCHEMA gct OWNER TO gct;
grant all privileges on schema gct to gct;

ALTER SCHEMA relsigct OWNER TO gct;
grant all privileges on schema relsigct to gct;

\q
EOF

cat <<EOF > /tmp/rename.sql
drop database if exists $dbtarget;
ALTER DATABASE $dbsource RENAME TO $dbtarget;
COMMENT ON DATABASE $dbtarget IS 'DUMP FILE: $filename [$(date '+%Y-%m-%d %H:%M')]';

\q
EOF

cat <<EOF > /tmp/backup_indicadores.sql
drop table if exists gct.gcttb119_amostra_entrega_indicador_original;
drop table if exists gct.gcttb124_amostra_termo_indicador_original;
drop table if exists gct.gcttb113_valor_indicador_original;

create table gct.gcttb119_amostra_entrega_indicador_original as select * from gct.gcttb119_amostra_entrega_indicador;
create table gct.gcttb124_amostra_termo_indicador_original as select * from gct.gcttb124_amostra_termo_indicador;
create table gct.gcttb113_valor_indicador_original as select * from gct.gcttb113_valor_indicador;
\q
EOF

$psql postgres < /tmp/psql_kill_connections.sql
$psql postgres < /tmp/users.sql
$psql postgres < /tmp/crebas.sql

if [ "$dbtarget" == 'gctschema' ];then
  $pg_restore_schema < "$filename"
else
  pg_restore  -l "$filename" > list_data.txt
  #sed -i '/TABLE DATA gct gcttb181\|TABLE DATA gct gcttb221\|TABLE DATA gct gcttb182\|TABLE DATA gct gcttb178\|TABLE DATA gct gcttb177\|TABLE DATA gct gcttb111/d' list_data.txt
  #sed -i '/TABLE DATA gct gcttb181\|TABLE DATA gct gcttb221\|TABLE DATA gct gcttb182\|TABLE DATA gct gcttb178\|TABLE DATA gct gcttb177\|TABLE DATA gct gcttb111\|LARGE OBJECT\|BLOB/d' list_data.txt
  sed -i '/BLOB\|TABLE DATA gct gcttb218\|TABLE DATA gct gcttb181\|TABLE DATA gct gcttb221\|TABLE DATA gct gcttb182\|TABLE DATA gct gcttb178\|TABLE DATA gct gcttb177\|TABLE DATA gct gcttb111/d' list_data.txt
  #sed -i '/TABLE DATA gct gcttb181\|TABLE DATA gct gcttb182\|TABLE DATA gct gcttb178\|TABLE DATA gct gcttb177\|TABLE DATA gct gcttb111/d' list_data.txt
  $pg_restore < "$filename"
fi

# RELSIGCT (SOMENTE SCHEMA)
$pg_restore_schema < RELSIGCT_PRD_13032017.backup

#
$psql postgres < /tmp/owners.sql
$psql postgres < /tmp/rename.sql
#

$psql $dbtarget < post-scripts.sql
$psql $dbtarget < to_json_function.sql

}

for ((i = 2; i <= $#; i++ )); do
  importar "$filename" "${!i}"
  date "+%Y-%m-%d %I:%M"
done
