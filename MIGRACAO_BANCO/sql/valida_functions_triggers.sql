CREATE EXTENSION IF NOT EXISTS plpgsql_check;

-- Valida funcoes comuns do schema gct
SELECT p.proname, (plpgsql_check_function(p.oid)).*
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
JOIN pg_language l ON l.oid = p.prolang
WHERE n.nspname = 'gct'
  AND l.lanname = 'plpgsql'
  AND p.prorettype <> 'pg_catalog.trigger'::regtype;

-- Valida funcoes de trigger (informando a tabela associada)
SELECT p.proname, t.tgrelid::regclass AS tabela,
       (plpgsql_check_function(p.oid, t.tgrelid)).*
FROM pg_trigger t
JOIN pg_proc p ON p.oid = t.tgfoid
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'gct'
  AND NOT t.tgisinternal;