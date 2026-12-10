# Análise dos Arquivos `pom.xml` em `src/`

Foram identificados **13 arquivos `pom.xml`** sob o diretório `src/`, organizados em **4 árvores de build Maven** distintas e **1 módulo dependente fora do aggregator**.

---

## 1. Visão Geral da Estrutura

| Projeto / Árvore | Coordenada (`groupId:artifactId:version`) | Packaging | Java | Módulos / Papel | Arquivo |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **sigct** (Pai) | `sigct:sigct:3.0.0` | `pom` | `1.8` | Aggregator principal (`sigct-ear`, `sigct-core`, `sigct-web`, `sigct-batch`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/pom.xml) |
| ↳ `sigct-ear` | `sigct:sigct-ear:3.0.0` | `ear` | `1.8` | Gera `sigct.ear` (Java EE 6, contextRoot `/sigct`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-ear/pom.xml) |
| ↳ `sigct-core` | `sigct:sigct-core:3.0.0` | `ejb` | `1.8` | Camada EJB 3.1, Hibernate, Swagger, POI, PDF, HttpClient | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-core/pom.xml) |
| ↳ `sigct-web` | `sigct:sigct-web:3.0.0` | `war` | `1.8` | Camada Web JSF 2 / RichFaces `4.3.7.Final`, JFreeChart, iTextPDF | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/pom.xml) |
| ↳ `sigct-batch` | `sigct:sigct-batch:3.0.0` | `jar` (padrão) | `1.8` | Utilitário/Batch com XStream `1.4.7` | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-batch/pom.xml) |
| **service-now-client** | `sigct:service-now-client:3.0.0` | `ejb` | `1.8` (herdado) | Parent `sigct:sigct:3.0.0`, fora de `<modules>` do `sigct` | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/service-now-client/pom.xml) |
| **sigct-backend** (Pai) | `sigct:sigct-backend:3.0.0` | `pom` | `1.8` | Aggregator (`sigct-backend-web`, `sigct-backend-ear`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-backend/pom.xml) |
| ↳ `sigct-backend-ear` | `sigct:sigct-backend-ear:3.0.0` | `ear` | `1.8` | Gera `sigct_backend.ear` (contextRoot `/sigct_backend`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-backend/sigct-backend-ear/pom.xml) |
| ↳ `sigct-backend-web` | `sigct:sigct-backend-web:3.0.0` | `war` | `1.8` | API REST (RESTEasy `2.3.10`, Swagger, JWT, Jackson, Hibernate, PostgreSQL) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-backend/sigct-backend-web/pom.xml) |
| **sigct-client** (Pai) | `sigct:sigct-client:3.0.0` | `pom` | **`1.7`** | Aggregator (`sigct-client-ear`, `sigct-client-web`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-client/pom.xml) |
| ↳ `sigct-client-ear` | `sigct:sigct-client-ear:3.0.0` | `ear` | `1.7` | Gera `sigct_client.ear` (contextRoot `/sigct-client`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-client/sigct-client-ear/pom.xml) |
| ↳ `sigct-client-web` | `sigct:sigct-client-web:3.0.0` | `war` | `1.7` | Cliente SOAP (Apache Axis `1.4`) consumindo `sigct-core` | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-client/sigct-client-web/pom.xml) |
| **Objetos_BD** | `br.gov.caixa.sigct:sigct-database:1.0.0` | `jar` (padrão) | Não definido | Projeto isolado de objetos de banco (`commons-io`, `postgresql`, `hibernate-core`) | [pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Objetos_BD/pom.xml) |

---

## 2. Arquitetura e Dependências por Bloco

### 2.1. `sigct` (`sigct-ear`, `sigct-core`, `sigct-web`, `sigct-batch`)
- **Stack alvo**: Java EE 6 (`jboss-javaee6-specs-bom` `2.0.0.Final`, `maven-ejb-plugin` `2.3` com `ejbVersion=3.1`, `maven-ear-plugin` `2.5` com `<version>6</version>`).
- **UI**: JSF (`com.sun.faces:jsf-api`) + RichFaces `4.3.7.Final` (`richfaces-bom`).
- **Persistência / Banco**: Hibernate `4.2.7.Final` (`provided`), driver PostgreSQL `42.2.14.jre7`.
- **Relatórios / Documentos**: Apache POI `3.10-FINAL` (`poi`, `poi-ooxml`, `poi-ooxml-schemas`), Flying Saucer `core-renderer:R8` + `com.lowagie:itext:2.0.8` no `sigct-core`; `com.itextpdf:itextpdf:5.0.6` e `jfreechart:1.0.13` no `sigct-web`.
- **Integração / Utilitários**: `swagger-jaxrs` / `swagger-core` `1.5.7`, `httpclient` `4.0.1`, `xstream` `1.4.7`, `gson` `2.2.4`, `jsoup` `1.8.1`, `guava` `13.0.1`.

### 2.2. `sigct-backend` (`sigct-backend-ear`, `sigct-backend-web`)
- **Stack alvo**: Java 1.8, Java EE 6 / JBoss (`jboss-javaee6-specs-bom:2.0.0.Final`), empacotado apenas como WAR dentro do EAR (`sigct_backend.ear` → `sigct_backend_web.war`).
- **REST / Segurança**: RESTEasy `2.3.10.Final` / `2.3.10.Final-redhat-1` (`provided`), `swagger-jaxrs` `1.5.7`, `jjwt` `0.9.1`, `jackson-databind` `2.9.10.8`, `gson` `2.2.4`.
- **Persistência / HTTP**: Hibernate `4.2.18.Final-redhat-2` (`provided`), PostgreSQL `42.2.14.jre7`, `commons-dbutils` `1.7`, `httpclient` `4.5.7`.

### 2.3. `sigct-client` (`sigct-client-ear`, `sigct-client-web`)
- **Stack alvo**: Java `1.7`, Java EE 6 (`javaee-api:6.0` `provided`).
- **Integração**: `org.apache.axis:axis:1.4` e dependência direta de `sigct:sigct-core:3.0.0`.

### 2.4. `service-now-client` e `Objetos_BD`
- `service-now-client` é um módulo EJB (`jjwt:0.9.1`, `jackson-databind:2.9.10.8`, `log4j:1.2.17`) vinculado ao pai `sigct:sigct:3.0.0`.
- `Objetos_BD` (`br.gov.caixa.sigct:sigct-database:1.0.0`) é totalmente independente dos demais POMs, com `commons-io:2.6`, `postgresql:9.1-901-1.jdbc4` (`provided`) e `hibernate-core:4.2.7.Final` (`provided`).

---

## 3. Inconsistências, Riscos e Pontos de Melhoria

> [!WARNING]
> **Incompatibilidade de versão Java em `sigct-client`**
> `sigct-client` compila com `maven.compiler.source/target` em `1.7`, mas `sigct-client-web` depende de `sigct-core`, cujo pai (`sigct`) compila em `1.8`. Isso pode gerar erro de `UnsupportedClassVersionError` ou falha de compilação caso `sigct-core` use bytecode Java 8.

1. **Caminhos Windows hardcoded em `sigct-batch`**:
   - Em [sigct-batch/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-batch/pom.xml#L37-L40), `maven-resources-plugin` usa `${basedir}\src\main\application\META-INF\` e `${basedir}\META-INF` com `\`, quebrando builds em Linux/macOS.
2. **Módulo `service-now-client` desconectado do aggregator**:
   - Declara `<parent>sigct:sigct:3.0.0</parent>` sem `<relativePath>`, mas não está em `<modules>` de [sigct/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/pom.xml#L11-L16). Exige `mvn install` prévio de `sigct` para resolver o parent.
3. **Divergência de versões entre projetos irmãos**:
   - `richfaces.version`: `4.3.7.Final` (`sigct`) vs `4.3.1.Final` (`sigct-backend`, `sigct-client`).
   - `hibernate-core`: `4.2.7.Final` (`sigct-core`, `Objetos_BD`) vs `4.2.18.Final-redhat-2` (`sigct-backend-web`).
   - `httpclient`: `4.0.1` (`sigct-core`) vs `4.5.7` (`sigct-backend-web`).
   - `postgresql`: `org.postgresql:postgresql:42.2.14.jre7` (`sigct-core`, `sigct-backend-web`) vs `postgresql:postgresql:9.1-901-1.jdbc4` (`Objetos_BD`).
   - `maven-compiler-plugin`: `2.3.2` (`sigct`, `sigct-client`) vs `3.8.1` (`sigct-backend`).
   - `sonar-maven-plugin`: `org.sonarsource.scanner.maven:3.0.2` (`sigct`) vs `org.codehaus.mojo:2.3` (`sigct-backend`, `sigct-client`).
4. **Escopos e duplicidades problemáticas**:
   - `junit:4.11` em [sigct-core/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-core/pom.xml#L170-L174) está sem `<scope>test</scope>`, sendo empacotado em runtime.
   - `commons-beanutils:1.9.1` e `commons-beanutils-core:1.8.3` coexistem em `sigct-core`.
   - `com.lowagie:itext:2.0.8` (`provided`) e `com.itextpdf:itextpdf:5.0.6` (`compile`) coexistem em `sigct-web`.
   - `commons-lang:20030203.000129` (artefato de 2003) usado em `sigct-core` e `sigct-web`, além de `commons-lang3:3.0` em `sigct-core`.
5. **Repositórios HTTP e descontinuados**:
   - `http://download.java.net/maven/2` (`sigct`, `sigct-backend`, `sigct-client`) e `http://dist.wso2.org/maven2/` (`sigct-backend`) usam HTTP puro — bloqueados por padrão no Maven 3.8.1+ (`maven-default-http-blocker`), além de `download.java.net` estar descontinuado.
6. **Dependências legadas / com histórico de vulnerabilidades (CVEs)**:
   - `log4j:log4j:1.2.17`, `jackson-databind:2.9.10.8`, `jjwt:0.9.1`, `xstream:1.4.7`, `commons-fileupload:1.2.2`, `axis:1.4`.
7. **Padronização menor**:
   - `<groupId>sigct</groupId>` sem prefixo reverso de domínio (diferente de `Objetos_BD` que usa `br.gov.caixa.sigct`).
   - Propriedades não utilizadas aparentes (`core.version`, `jboss-as.skip`) nos POMs pais.
   - `Objetos_BD` não define `<maven.compiler.source/target>` nem `<project.build.sourceEncoding>`.
