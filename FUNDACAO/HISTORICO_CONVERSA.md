# HISTORICO_CONVERSA.md

## Objetivo

Registrar a evolução das discussões realizadas durante a fase de descoberta e planejamento da migração do SIGCT.

---

# Etapa 1 - Migração JBoss EAP 7.4

## Pergunta Inicial

Avaliar a migração do SIGCT do JBoss EAP 6.4 para JBoss EAP 7.4.

## Discussões

- Riscos da migração.
- Compatibilidade Java 8.
- Compatibilidade Hibernate.
- Compatibilidade RichFaces.
- Estratégias de homologação.

## Conclusão

A migração é viável, porém RichFaces e APIs proprietárias do JBoss representam os principais riscos.

---

# Etapa 2 - Avaliação do Hibernate

## Perguntas

- Como empacotar o Hibernate?
- Vale manter Hibernate 4.2.7?
- Qual versão vem no EAP 7.4?

## Achados

- Hibernate atual: 4.2.7.Final.
- Declarado como provided.
- EAP 7.4 utiliza stack Hibernate 5.3.x.
- SICVE precisou atualizar Hibernate.

## Conclusão

Não assumir compatibilidade automática.

---

# Etapa 3 - Avaliação do RichFaces

## Perguntas

- Necessário atualizar?
- Qual versão utilizar?

## Achados

- Sistema utiliza RichFaces 4.3.7.Final.
- SICVE atualizou para 4.5.17.Final.
- Houve ajustes de código.

## Conclusão

RichFaces é o maior risco identificado até o momento.

---

# Etapa 4 - Análise dos POMs

## Arquivos analisados

- pom.xml raiz
- sigct-core
- sigct-ear
- sigct-batch

## Achados

- Hibernate 4.2.7 provided.
- jboss-ejb3-ext-api.
- Java EE 6.
- RichFaces 4.3.7.

---

# Etapa 5 - Análise da Persistência

## Arquivos analisados

- persistence.xml
- Container.java
- Filter.java

## Achados

- EntityManager predominante.
- Native Queries predominantes.
- Baixa dependência direta de APIs Hibernate.

---

# Etapa 6 - Serviços EJB

## Arquivos analisados

- MovimentacaoTermosService
- MovimentacaoTermosServiceCore

## Achados

- EJB padrão.
- Uso confirmado de:
  - @TransactionTimeout
  - org.jboss.ejb3.annotation

---

# Etapa 7 - Análise dos ORM XML

## Arquivo analisado

- movimentacao_termos_orm.xml

## Achados

- Uso intenso de named-native-query.
- SQL nativo PostgreSQL.
- Sem hibernate-mapping proprietário.

---

# Etapa 8 - SICVE

## Informações fornecidas

- Empacotamento do Hibernate não resolveu.
- RichFaces precisou ser atualizado.
- Hibernate precisou ser atualizado.
- Houve alterações de código.

## Impacto

Adotado cenário pessimista para planejamento.

---

# Etapa 9 - PostgreSQL

## Discussão

Infraestrutura informou:

- PostgreSQL 9.1 pode ser mantido.
- Recomendação: PostgreSQL 13 ou superior.

## Decisão

ADR-001:

Manter PostgreSQL 9.1 durante a migração para EAP 7.4.

---

# Etapa 10 - Governança

## Documentos criados

- README
- Plano Diretor
- ADR-001
- RACI
- Critérios de Aceite
- Inventários
- Backlog
- TODO
- ROADMAP

---

# Próximos Passos

## Prioridade P1

- Atualização RichFaces.
- Inventário APIs JBoss.
- Inventário Hibernate.
- PoC EAP 7.4.

## Prioridade P2

- Inventário RichFaces.
- Inventário JSF.
- Inventário Deprecated.

## Prioridade P3

- Vulnerabilidades.
- PostgreSQL 13+.
- PostgreSQL 16.

---

# Estado Atual

## Concluído

- Baseline arquitetural.
- Análise Hibernate.
- Análise Persistência.
- Análise ORM XML.
- ADR-001.

## Pendente

- Inventários quantitativos.
- PoC EAP 7.4.
- Homologação.
- Migração.