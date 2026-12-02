# Inventário do Esquema GCT

## Objetivos
- Inventariar objetos do esquema.
- Identificar riscos para PostgreSQL 16.
- Apoiar homologação funcional.

## Estatísticas Gerais

### Quantidade de objetos
```sql
SELECT c.relkind, COUNT(*)
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'gct'
GROUP BY c.relkind;
```

### Funções
```sql
SELECT n.nspname, COUNT(*)
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
JOIN pg_language l ON l.oid = p.prolang
WHERE l.lanname = 'plpgsql'
GROUP BY n.nspname;
```

Resultado conhecido:
- gct: 672 funções PL/pgSQL.

## Inventário de tabelas
```sql
SELECT *
FROM pg_tables
WHERE schemaname='gct';
```

## Views
```sql
SELECT *
FROM information_schema.views
WHERE table_schema='gct';
```

## Triggers
```sql
SELECT *
FROM information_schema.triggers
WHERE trigger_schema='gct';
```

## Sequences
```sql
SELECT *
FROM information_schema.sequences
WHERE sequence_schema='gct';
```
