# Comparador Automático PostgreSQL 9.1 x 16

## Estratégia
Executar a mesma função nos dois bancos e comparar o resultado.

## Estrutura de Casos de Teste

```sql
CREATE TABLE teste_funcao(
    id serial,
    funcao varchar(200),
    parametros text
);
```

## Exemplo Python

```python
import psycopg2
import pandas as pd

# Executa mesma função em ambos os bancos
# Compara resultado
# Gera CSV de divergências
```

## Saída Esperada

| Função | PG91 | PG16 | Igual |
|---------|------|------|------|

## Funções Prioritárias
- Faturamento
- Indicadores
- Distribuição de Custos
- Memória de Cálculo
