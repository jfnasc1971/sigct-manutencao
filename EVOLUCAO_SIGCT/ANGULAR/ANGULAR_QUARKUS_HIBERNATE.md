# Hibernate no Quarkus

## Continuidade Tecnológica

O Hibernate continua sendo utilizado normalmente no Quarkus.

Permanece válido:

- JPA
- EntityManager
- JPQL
- Criteria API
- Native Queries
- Transações

## Exemplo

```java
@Inject
EntityManager em;
```

## Recomendação para o SIGCT

Preservar:

- Entidades JPA
- Mapeamentos Hibernate
- Consultas SQL nativas
- Chamadas às funções PL/pgSQL
