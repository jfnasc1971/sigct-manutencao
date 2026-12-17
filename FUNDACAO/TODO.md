# TODO V1.5
## Inventários Necessários para Produção da Baseline Definitiva

Status atual:

```text
V1.4 = Baseline Arquitetural
V1.5 = Baseline Quantitativa e Executiva
```

A V1.5 somente poderá ser considerada definitiva após execução dos levantamentos abaixo.

---

# PRIORIDADE P1
## Inventário de RichFaces

Objetivo:

Mensurar o esforço de atualização:

```text
RichFaces 4.3.7.Final
↓
RichFaces 4.5.17.Final
```

### Executar

```bash
grep -R "<rich:" .
grep -R "<a4j:" .
```

### Levantar

- quantidade de páginas XHTML impactadas;
- quantidade de componentes RichFaces;
- quantidade de componentes Ajax;
- componentes mais utilizados.

### Consolidar

| Componente | Quantidade |
|------------|------------|
| rich:dataTable | |
| rich:extendedDataTable | |
| rich:popupPanel | |
| rich:fileUpload | |
| rich:calendar | |
| a4j:support | |
| a4j:region | |
| a4j:commandButton | |

---

# PRIORIDADE P1
## Inventário de APIs Proprietárias JBoss

Objetivo:

Mensurar o esforço de remoção/substituição de APIs JBoss.

### Executar

```bash
grep -R "org.jboss" .
grep -R "TransactionTimeout" .
```

### Consolidar

| API | Quantidade | Classe |
|------|------|------|
| TransactionTimeout | | |
| org.jboss.ejb3 | | |
| org.jboss.* | | |

### Identificar

- alternativa recomendada;
- risco;
- urgência.

---

# PRIORIDADE P1
## Inventário Hibernate

Objetivo:

Mensurar impacto da evolução:

```text
Hibernate 4.2.7.Final
↓
Hibernate 5.3.x
```

### Executar

```bash
grep -R "org.hibernate" .
grep -R "Criteria" .
grep -R "DetachedCriteria" .
grep -R "Restrictions" .
grep -R "SessionFactory" .
grep -R "UserType" .
grep -R "Interceptor" .
```

### Consolidar

| Item | Quantidade |
|--------|--------|
| EntityManager | |
| Session | |
| SessionFactory | |
| Criteria | |
| DetachedCriteria | |
| Restrictions | |
| UserType | |
| Interceptor | |

---

# PRIORIDADE P1
## dependency-tree completo

### Executar

```bash
mvn dependency:tree > dependency-tree.txt
```

### Objetivo

- identificar dependências transitivas;
- identificar conflitos;
- identificar bibliotecas descontinuadas;
- identificar riscos de vulnerabilidade.

---

# PRIORIDADE P1
## sigct-web

Necessário disponibilizar:

```text
sigct-web/pom.xml
```

### Objetivo

Analisar:

- JSF
- RichFaces
- Dependências Web
- Servlet
- CDI

---

# PRIORIDADE P1
## JSF

Disponibilizar:

```text
faces-config.xml
```

e

```text
web.xml
```

### Objetivo

Avaliar:

- versão JSF;
- navigation-rules;
- managed-beans;
- configurações legadas.

---

# PRIORIDADE P2
## Quantidade de XHTML

### Executar

```bash
find . -name "*.xhtml"
```

ou

```bash
find . -name "*.xhtml" | wc -l
```

### Consolidar

| Métrica | Valor |
|-----------|----------|
| XHTML | |

---

# PRIORIDADE P2
## Quantidade de ORM XML

### Executar

```bash
find . -name "*_orm.xml"
```

ou

```bash
find . -name "*_orm.xml" | wc -l
```

### Consolidar

| Métrica | Valor |
|-----------|----------|
| ORM XML | |

---

# PRIORIDADE P2
## Quantidade de EJBs

### Executar

```bash
grep -R "@Stateless" .
grep -R "@Stateful" .
```

### Consolidar

| Tipo | Quantidade |
|---------|---------|
| Stateless | |
| Stateful | |

---

# PRIORIDADE P2
## Inventário Deprecated

### Executar

```bash
grep -R "@Deprecated" .
```

### Consolidar

| Tipo | Quantidade |
|------------|------------|
| Classes Deprecated | |
| Métodos Deprecated | |
| Campos Deprecated | |

---

# PRIORIDADE P2
## Vulnerabilidades

### Objetivo

Avaliar:

- Log4J
- HttpClient
- XStream
- Guava
- Swagger
- POI

### Produzir

| Biblioteca | Atual | 