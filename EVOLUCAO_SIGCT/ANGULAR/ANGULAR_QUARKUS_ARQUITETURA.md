# Arquitetura Proposta

## Frontend

- Angular
- Consumo de APIs REST
- Integração via OpenAPI

## Backend

- Java 17
- Quarkus
- RESTEasy Reactive
- CDI
- Hibernate ORM

## Persistência

- PostgreSQL 16
- Funções PL/pgSQL existentes
- JDBC Driver 42.x

## Fluxo

Usuário
→ Angular
→ API REST
→ Quarkus
→ PostgreSQL
→ Functions GCT
