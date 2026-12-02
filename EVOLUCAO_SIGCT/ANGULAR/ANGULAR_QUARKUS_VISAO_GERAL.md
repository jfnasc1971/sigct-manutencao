# Angular + Quarkus para Modernização do SIGCT

## Visão Geral

O SIGCT possui uma característica relevante: grande parte das regras de negócio está concentrada no banco de dados PostgreSQL, por meio de 672 funções PL/pgSQL.

Essa arquitetura favorece uma modernização gradual da camada de apresentação e serviços sem necessidade de reescrita imediata das regras de negócio.

## Arquitetura Atual

Navegador
→ RichFaces/JSF
→ JBoss EAP 6.4
→ EJB/JPA
→ PostgreSQL 9.1

## Arquitetura Alvo

Angular
→ REST API
→ Quarkus
→ Hibernate/JPA
→ PostgreSQL 16
→ Functions GCT

## Benefícios

- Interface moderna.
- APIs REST padronizadas.
- Menor dependência de servidor de aplicação tradicional.
- Evolução incremental.
- Preservação das regras de negócio existentes.
