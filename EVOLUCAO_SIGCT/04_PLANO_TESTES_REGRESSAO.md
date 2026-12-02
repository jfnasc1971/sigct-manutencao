# Plano de Testes de Regressão

## Objetivo
Garantir resultados idênticos entre PostgreSQL 9.1 e PostgreSQL 16.

## Critério de Aprovação
Diferença aceitável:

0,00

## Cenários

### 1. Faturamento
- Geração
- Recálculo
- Refaturamento
- Ajustes

### 2. Equipes
- Inclusão
- Exclusão
- Vigência
- Perfil

### 3. Distribuição de Custos
Exemplo:

```sql
SELECT gct.gctfn129_consolidar_dstrbco_custos(...);
```

### 4. Indicadores
- IE
- IP
- IQNP
- IQRD
- IT
- FNS

### 5. Memória de Cálculo
Comparar:
- subtotais
- totais
- relatórios

### 6. Anexos/BLOB
- Upload
- Download
- Exclusão

### 7. Consultas Operacionais
- Contratos
- Equipes
- Faturas

### 8. Processamentos em Lote
- Fechamento
- Consolidação
- Distribuição de custos
