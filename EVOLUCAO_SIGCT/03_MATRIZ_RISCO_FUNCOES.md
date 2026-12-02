# Matriz de Risco das Funções GCT

## Classificação de Risco

### R1 - Baixo
- SELECT simples
- CRUD simples

### R2 - Médio
- FOR
- LOOP
- CURSOR
- TEMP TABLE

### R3 - Alto
- EXECUTE
- RETURN QUERY EXECUTE

### R4 - Muito Alto
- pg_class
- pg_proc
- pg_type
- pg_attribute
- pg_namespace

### R5 - Crítico
- oid
- pg_largeobject
- lo_import
- lo_export

## Consulta de Classificação

```sql
SELECT
    proname,
    CASE
        WHEN prosrc ~* 'pg_largeobject|oid|lo_import|lo_export' THEN 'R5'
        WHEN prosrc ~* 'pg_proc|pg_class|pg_attribute|pg_type|pg_namespace' THEN 'R4'
        WHEN prosrc ~* '\mEXECUTE\M' THEN 'R3'
        WHEN prosrc ~* '\mCURSOR\M|\mLOOP\M|\mFOR\M' THEN 'R2'
        ELSE 'R1'
    END risco
FROM pg_proc p
JOIN pg_namespace n ON n.oid=p.pronamespace
WHERE n.nspname='gct';
```

## Criticidade
- C1 Utilitário
- C2 Consulta
- C3 Cálculo
- C4 Indicadores/Custos
- C5 Faturamento/Fechamento
