# Proposta de Modernização Tecnológica do SIGCT

## Contexto
- PostgreSQL 9.1
- JBoss EAP 6.4
- Java 8
- JSF/RichFaces 4.5.17.Final
- 672 funções PL/pgSQL no esquema GCT

## Stack alvo proposto
- PostgreSQL 16
- JBoss EAP 7.4
- Java 17
- PrimeFaces 8
- JSF 2.3 (javax.*)
- Driver PostgreSQL JDBC 42.x

## Conteúdo do estudo
- Avaliação da migração PostgreSQL 9.1 → 16
- Inventário do esquema GCT
- Análise das 672 funções
- Matriz de riscos
- Plano de testes de regressão
- Comparador automático PG 9.1 x PG 16
- Avaliação RichFaces → PrimeFaces
- Roadmap de modernização

## Conclusões
O principal desafio não é a migração tecnológica, mas a preservação do comportamento funcional das regras de negócio implementadas no banco de dados.

Recomenda-se priorizar a migração para PostgreSQL 16 e implantar uma estratégia de homologação baseada na comparação automática dos resultados produzidos pelos dois ambientes.
