# Angular + Quarkus para Modernização do SIGCT

## Visão Geral

O SIGCT possui uma característica relevante: grande parte das regras de negócio está concentrada no banco de dados PostgreSQL, por meio de 672 funções PL/pgSQL.

Essa arquitetura favorece uma modernização gradual da camada de apresentação e serviços sem necessidade de reescrita imediata das regras de negócio.

## Arquitetura Atual

Navegador
→ RichFaces/JSF
→ JBoss EAP 6.4
→ EJB/JPA
→ JDK 1.8
→ PostgreSQL 9.1

## Arquitetura Alvo

Angular 21
→ REST API
→ Quarkus 3.4.3.Final
→ Hibernate/JPA
→ JDK 21 LTS
→ PostgreSQL 16

## Benefícios

- Interface moderna.
- APIs REST padronizadas.
- Menor dependência de servidor de aplicação tradicional.
- Evolução incremental.
- Preservação das regras de negócio existentes.
