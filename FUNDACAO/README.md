# SIGCT - PLANO DIRETOR DE MIGRAÇÃO
## JBoss EAP 6.4 → JBoss EAP 7.4

**Versão:** 1.4  
**Status:** Baseline Arquitetural Consolidada  
**Data:** Dezembro/2026

---

# 1. VISÃO EXECUTIVA

## Objetivo

Migrar o SIGCT do ambiente atual para o JBoss EAP 7.4 preservando integralmente o comportamento funcional da aplicação e minimizando riscos operacionais.

A estratégia adotada prioriza a migração da plataforma de aplicação, mantendo inicialmente Java 8 e PostgreSQL 9.1 para reduzir a quantidade de variáveis envolvidas na implantação.

---

# 2. CONTEXTO ATUAL

## Plataforma Atual

```text
Java 8
JBoss EAP 6.4
PostgreSQL 9.1
JSF
RichFaces 4.3.7.Final
Hibernate 4.2.7.Final
EAR + EJB + WAR
```

---

## Motivadores da Migração

### Técnicos

- Obsolescência do JBoss EAP 6.4.
- Obsolescência do RichFaces.
- Evolução da infraestrutura corporativa.
- Redução do risco operacional.
- Maior facilidade de suporte.

### Operacionais

- Alinhamento com plataformas atualmente suportadas.
- Melhoria da sustentação.
- Redução de dependências legadas.

---

# 3. ESCOPO

## Escopo Obrigatório

### Plataforma

- JBoss EAP 7.4
- Java 8

### Aplicação

- Atualização RichFaces.
- Adequações Hibernate.
- Ajustes JSF.
- Ajustes CDI.
- Ajustes EJB.
- Ajustes de APIs proprietárias do JBoss.

### Homologação

- Login
- Contratos
- Equipes
- Solicitações
- Pagamentos
- Relatórios
- Batch

---

## Escopo de Modernização (Fora da Fase Atual)

### Banco

```text
PostgreSQL 13+
PostgreSQL 16
```

### Plataforma

```text
Java 11
Java 17
Java 21
```

### Arquitetura

```text
Angular
Quarkus
Microsserviços
```

### Qualidade

```text
Eliminação de deprecateds
Atualização de bibliotecas
Correção de vulnerabilidades
```

---

# 4. PREMISSAS

## Negócio

- Nenhuma regra de negócio será alterada.
- Nenhum cálculo funcional será alterado.
- Nenhuma regra existente será reimplementada.

## Banco

- PostgreSQL 9.1 será mantido.
- Estrutura do banco será preservada.
- Functions PL/pgSQL permanecerão inalteradas.

## Aplicação

- Estrutura EAR/EJB/WAR será mantida.
- Java 8 será mantido.

---

# 5. RESTRIÇÕES

## Infraestrutura

- Não alterar instalação base do EAP 7.4.
- Não remover módulos globais do servidor.
- Não customizar o ambiente corporativo.

## Banco

- Não alterar schema.
- Não alterar tabelas.
- Não alterar funções.

## Aplicação

- Evitar refatoração desnecessária.
- Alterar somente o necessário para compatibilidade.

---

# 6. ADR-001
## Estratégia PostgreSQL

### Decisão

Manter:

```text
PostgreSQL 9.1
```

durante a migração para EAP 7.4.

### Justificativa

A aplicação já possui riscos relevantes em:

- RichFaces
- Hibernate
- APIs proprietárias do JBoss

A manutenção do PostgreSQL reduz variáveis e facilita a identificação da causa raiz de problemas.

---

## Informação da Infraestrutura

Retorno da equipe de infraestrutura:

> É possível manter o PostgreSQL 9.1. Entretanto, o ideal seria operar em PostgreSQL 13 ou superior.

---

## Estratégia

### Fase 1

```text
PostgreSQL 9.1
+
JBoss EAP 7.4
```

### Fase 2

Avaliar:

```text
PostgreSQL 9.1
↓
PostgreSQL 13+
```

ou

```text
PostgreSQL 16
```

---

# 7. ARQUITETURA ATUAL

```text
Usuário
  ↓
RichFaces
  ↓
JSF
  ↓
EJB
  ↓
Container
  ↓
EntityManager
  ↓
Hibernate
  ↓
PostgreSQL
```

---

# 8. ARQUITETURA ALVO

```text
Usuário
  ↓
RichFaces 4.5.17.Final
  ↓
JSF
  ↓
EJB
  ↓
Container
  ↓
EntityManager
  ↓
Hibernate compatível EAP 7.4
  ↓
PostgreSQL 9.1
```

---

# 9. ARTEFATOS ANALISADOS

## Build

### pom.xml (raiz)

Principais achados:

```text
RichFaces 4.3.7.Final
Java EE 6
Java 8
```

---

### sigct-core

Identificado:

```text
hibernate-core 4.2.7.Final
hibernate-commons-annotations
javaee-api 6.0
jboss-ejb3-ext-api
```

---

### sigct-ear

Identificado:

```text
defaultLibBundleDir = lib
```

---

### sigct-batch

Identificado:

```text
Log4J
XStream
```

---

## Persistência

### persistence.xml

Identificado:

```xml
org.hibernate.ejb.HibernatePersistence
```

e

```xml
org.hibernate.dialect.PostgreSQLDialect
```

---

### Container.java

Identificado:

```java
EntityManager
persist
merge
remove
createQuery
createNativeQuery
```

---

### Filter.java

Estrutura simples.

Sem risco identificado.

---

## Services

### MovimentacaoTermosService

Analisado.

---

### MovimentacaoTermosServiceCore

Identificado:

```java
@Stateless
@TransactionAttribute
@TransactionTimeout
```

---

## ORM XML

### movimentacao_termos_orm.xml

Identificado:

```text
named-native-query
SQL PostgreSQL
```

Ausência de:

```text
hibernate-mapping
composite-id
formula
filter-def
```

---

# 10. ACHADOS TÉCNICOS

## ACHADO A-001

### Descrição

RichFaces 4.3.7.Final.

### Risco

Muito Alto.

### Evidência

Projeto SICVE precisou atualizar para 4.5.17.Final.

### Ação

Atualizar RichFaces.

---

## ACHADO A-002

### Descrição

Dependência:

```xml
org.jboss.ejb3:jboss-ejb3-ext-api
```

### Risco

Alto.

### Ação

Inventariar todas as ocorrências.

---

## ACHADO A-003

### Descrição

Uso de:

```java
@TransactionTimeout
```

### Risco

Alto.

### Ação

Levantar todas as ocorrências.

---

## ACHADO A-004

### Descrição

Hibernate 4.2.7.Final está definido como:

```xml
<scope>provided</scope>
```

### Risco

Médio.

### Ação

Avaliar estratégia Hibernate.

---

## ACHADO A-005

### Descrição

Persistência baseada em:

```java
EntityManager
```

### Risco

Baixo/Médio.

### Ação

Validar compatibilidade JPA/Hibernate.

---

# 11. MATRIZ DE RISCOS

| ID | Risco | Probabilidade | Impacto | Prioridade |
|-----|-----|-----|-----|-----|
| R001 | RichFaces | Alta | Alto | Crítica |
| R002 | APIs Proprietárias JBoss | Média | Alto | Alta |
| R003 | Hibernate | Média | Médio | Média |
| R004 | CDI/Weld | Média | Médio | Média |
| R005 | JSF | Média | Médio | Média |
| R006 | PostgreSQL 9.1 | Baixa | Baixo | Baixa |
| R007 | Batch | Baixa | Baixo | Baixa |

---

# 12. MATRIZ DE DEPENDÊNCIAS

## Obrigatórias para Migração

| Biblioteca | Atual | Alvo |
|------------|--------|--------|
| RichFaces | 4.3.7.Final | 4.5.17.Final |

---

## Fortemente Candidatas

| Biblioteca | Atual | Possível Alvo |
|------------|--------|--------|
| Hibernate | 4.2.7.Final | 5.3.x |

---

## Vulnerabilidades

| Biblioteca | Atual |
|------------|--------|
| Log4J | 1.2.17 |
| HttpClient | 4.0.1 |
| XStream | 1.4.7 |

---

## Modernização

| Biblioteca | Atual |
|------------|--------|
| Guava | 13.0.1 |
| Gson | 2.2.4 |
| POI | 3.10 |
| Swagger | 1.5.7 |

---

# 13. LIÇÕES APRENDIDAS DO SICVE

## RichFaces

Necessário:

```text
4.3.x
↓
4.5.17.Final
```

---

## Hibernate

Empacotamento sozinho não resolveu.

Foi necessária atualização.

---

## Código

Foram necessárias adequações em:

- RichFaces
- Hibernate
- Imports
- Compatibilidade de framework

---

# 14. INVENTÁRIOS NECESSÁRIOS

## Hibernate

```bash
grep -R "org.hibernate" .
grep -R "Criteria" .
grep -R "DetachedCriteria" .
grep -R "Restrictions" .
grep -R "SessionFactory" .
grep -R "UserType" .
```

## JBoss

```bash
grep -R "org.jboss" .
grep -R "TransactionTimeout" .
```

## RichFaces

```bash
grep -R "<rich:" .
grep -R "<a4j:" .
```

## Deprecated

```bash
grep -R "@Deprecated" .
```

---

# 15. SCRIPTS GIT BASH

## Dependências

```bash
mvn dependency:tree > dependency-tree.txt

mvn dependency:list > dependency-list.txt
```

## Estrutura

```bash
find . -type d
```

## XHTML

```bash
find . -name "*.xhtml"
```

## ORM XML

```bash
find . -name "*_orm.xml"
```

## EJB

```bash
grep -R "@Stateless" .
grep -R "@Stateful" .
```

---

# 16. RACI

| Atividade | Negócio | Fábrica | Infra | DBA | Homologação |
|------------|------------|------------|------------|------------|------------|
| Inventários | C | R | I | I | I |
| EAP 7.4 | I | C | R/A | I | I |
| RichFaces | I | R/A | I | I | C |
| Hibernate | I | R/A | I | C | C |
| Testes | C | R | I | I | A |
| Go Live | A | R | R | C | C |

---

# 17. CRITÉRIOS DE GO / NO-GO

## GO

- Login aprovado.
- Contratos aprovados.
- Solicitações aprovadas.
- Pagamentos aprovados.
- Batch aprovado.
- Homologação aprovada.

---

## NO-GO

- Falha de login.
- Falha de autenticação.
- Falha em pagamentos.
- Batch inoperante.

---

# 18. CRITÉRIOS DE ACEITE

- EAR implantado.
- Login funcionando.
- Contratos homologados.
- Equipes homologadas.
- Solicitações homologadas.
- Pagamentos homologados.
- Relatórios homologados.
- Batch homologado.
- Sem regressões críticas.

---

# 19. BACKLOG PRIORIZADO

## P1

- Atualizar RichFaces para 4.5.17.
- Inventariar APIs JBoss.
- Inventariar TransactionTimeout.
- Realizar PoC EAP 7.4.

## P2

- Avaliar Hibernate 5.3.
- Inventário RichFaces.
- Inventário JSF.

## P3

- Inventário Vulnerabilidades.
- Inventário Deprecated.

## P4

- PostgreSQL 13+.
- PostgreSQL 16.

---

# 20. ROADMAP

## Fase 1

```text
Migração EAP 7.4
```

## Fase 2

```text
PostgreSQL 13+
```

## Fase 3

```text
Java 17+
```

## Fase 4

```text
Modernização Frontend
```

---

# 21. STATUS

## Concluído

✅ Baseline Arquitetural

✅ ADR-001

✅ Análise dos POMs

✅ Análise da Persistência

✅ Análise dos Services

✅ Análise do ORM XML

---

## Em Andamento

⏳ Inventário Hibernate

⏳ Inventário JBoss

⏳ Inventário RichFaces

---

## Pendente

⏳ PoC EAP 7.4

⏳ Homologação

⏳ Go Live

---

# 22. PRÓXIMA VERSÃO DA DOCUMENTAÇÃO

## V1.5

Complementar com:

- resultado dos inventários;
- dependency-tree completo;
- faces-config.xml;
- web.xml;
- sigct-web/pom.xml;
- contagem de componentes RichFaces;
- contagem de Deprecateds;
- contagem de APIs JBoss;
- estimativa quantitativa de esforço.