#!/bin/bash

# LOCAL
# 9.1
pgpwd="postgres"; host="localhost"; username="postgres"; port=5432

# 11
#pgpwd="postgres"; host="localhost"; username="postgres"; port=5433

# 14
#pgpwd="postgres"; host="localhost"; username="postgres"; port=5434

# FABRICA
#pgpwd="postgres"; host="192.168.229.46"; username="postgres"

# JBOSS sctdeapllx0017.df.caixa
#pgpwd="gct"; host="sctdedadlx0015.df.caixa"; username="gct"

# JBOSS sctdeapllx0018.df.caixa
#pgpwd="gct"; host="sctdedadlx0012.df.caixa"; username="gct"

# Integracao RTC/Planilhas
#pgpwd="postgres"; host="192.168.229.59"; username="postgres"

export PGPASSWORD="$pgpwd"
psql="psql -h $host -p $port -U $username"
#pg_restore="pg_restore -h $host -p $port -U $username -L list_data.txt -v -x -d $dbsource"
pg_restore="pg_restore -h $host -p $port -U $username -v -x -d $dbsource"
pg_restore_schema="pg_restore -s -h $host -p $port -U $username -v -x -d $dbsource"
pg_dump="pg_dump -h $host -p $port -v -U $username -Fc"
vacuumdb="vacuumdb -v -h $host -p $port -U $username"
