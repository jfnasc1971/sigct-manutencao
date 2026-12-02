# Migração PostgreSQL 9.1 para PostgreSQL 16 - SIGCT

## Contexto
O esquema gct possui 672 funções PL/pgSQL, caracterizando uma camada relevante de regras de negócio no banco de dados.

## Recomendação
Migrar diretamente do PostgreSQL 9.1 para PostgreSQL 16.

Motivos:
- PostgreSQL 11 encontra-se em fim de vida.
- Evita dupla homologação (9.1→11 e 11→16).
- PL/pgSQL possui alta compatibilidade entre versões.

## Inventário identificado

| Linguagem | Quantidade |
|------------|-----------:|
| internal | 2188 |
| plpgsql | 672 |
| c | 93 |
| sql | 61 |

Todas as 672 funções PL/pgSQL pertencem ao esquema gct.

## Principais riscos
- Uso de OID.
- Uso de Large Objects (BLOB).
- SQL dinâmico.
- Consultas a catálogos internos.
- Divergências funcionais em cálculos de faturamento, indicadores e custos.

## Ordem recomendada de modernização
1. PostgreSQL 9.1 → 16
2. JBoss EAP 6.4 → 7.4
3. RichFaces → PrimeFaces
4. Java 8 → Java 17
