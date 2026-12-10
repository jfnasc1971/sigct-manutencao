# Plano: Bibliotecas Proprietárias, Acoplamento JBoss e Itens Fora do Padrão

Este documento mapeia todas as dependências **JBoss/RedHat**, **bibliotecas com licença restritiva ou fora do padrão** e **JARs locais em `WEB-INF/lib`** encontrados em `src/`, organizados por nível de acoplamento e esforço de remoção/padronização.

---

## 1. Inventário de Dependências JBoss / RedHat

### 1.1. Acoplamento no Código-Fonte (Exige refatoração Java)
Foram encontrados imports diretos de APIs proprietárias do JBoss nos fontes:

| API JBoss | Ocorrências | Impacto / Alternativa |
| :--- | :--- | :--- |
| `org.jboss.ejb3.annotation.TransactionTimeout` | Dezenas de classes em `sigct-core` (services) e `sigct-web` (beans, schedules, tasks) | Específico do JBoss EJB3. Para portabilidade, exige substituir por configuração no descriptor (`ejb-jar.xml` / container) ou timeout padrão do servidor alvo. |
| `org.jboss.ejb3.annotation.SecurityDomain` | `ContratoRest.java`, `VdpRest.java`, `FornecedoresRest.java` (`sigct-core`) | Específico do JBoss. Em outros servidores, configura-se via descriptor (`web.xml` / `ejb-jar.xml` / `jboss-ejb3.xml`). |
| `org.jboss.resteasy.*` (`ProxyFactory`, `ClientResponse`, `ApacheHttpClient4Executor`, `ResteasyProviderFactory`, `JAXBXmlTypeProvider`) | `IRtcService.java`, `RtcService.java` (`sigct-backend-web`) | Cliente REST proprietário do RESTEasy 2.x. Pode ser migrado para `javax.ws.rs.client.Client` (JAX-RS 2.0 padrão) ou `HttpClient` padrão. |
| `org.jboss.logging.Logger` | `UtilLocal.java` (`sigct-backend-web`) | Substituível diretamente por `org.slf4j.Logger` ou `java.util.logging.Logger`. |

### 1.2. Acoplamento apenas em `pom.xml` (Sem mudança de código Java)

| Artefato / Propriedade / Repositório | Onde está | Ação recomendada |
| :--- | :--- | :--- |
| `org.jboss.spec:jboss-javaee6-specs-bom:2.0.0.Final` | `sigct`, `sigct-backend`, `sigct-client` | Substituir por `javax:javaee-api:6.0` (`provided`), já utilizado em `sigct-core`, `sigct-web` e `sigct-client-web`. |
| `org.jboss.spec:jboss-javaee-6.0:3.0.3.Final` | `sigct-backend-web` | Substituir por `javax:javaee-api:6.0` (`provided`). |
| `org.jboss.spec.javax.transaction:jboss-transaction-api_1.1_spec` | `sigct-core`, `sigct-backend-web` | Remover (já incluído em `javaee-api:6.0`). |
| Qualificadores `-redhat-*` (`hibernate-core:4.2.18.Final-redhat-2`, `hibernate-entitymanager:4.2.18.Final-redhat-2`, `resteasy-jaxb-provider:2.3.10.Final-redhat-1`, `javax.ws.rs-api:2.0.1.redhat-1`) | `sigct-core`, `sigct-backend-web` | Trocar pelas versões comunitárias equivalentes no Maven Central (ex.: `4.2.18.Final` / `4.2.7.Final`, `2.3.10.Final`, `javax.ws.rs-api:2.0.1`). |
| Repositórios RedHat / JBoss (`maven.repository.redhat.com/ga/`, `repository.jboss.org/...`) | `sigct`, `sigct-backend`, `sigct-client` | Remover após eliminar os artefatos `-redhat-*` e dependências exclusivas do repo JBoss. |
| Propriedade `<jboss-as.skip>true</jboss-as.skip>` | `sigct`, `sigct-backend`, `sigct-client` | Remover (propriedade órfã sem plugin `jboss-as-maven-plugin` declarado). |

---

## 2. Bibliotecas Proprietárias, Locais ou Fora do Padrão

### 2.1. JARs commitados manualmente em `WEB-INF/lib/` (Anti-padrão Maven)
Existem **7 arquivos `.jar`** versionados diretamente dentro de `src/main/webapp/WEB-INF/lib/`:
- [sigct-backend-web/src/main/webapp/WEB-INF/lib](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-backend/sigct-backend-web/src/main/webapp/WEB-INF/lib):
  - `joda-time-2.4.jar` (o `pom.xml` já declara `joda-time:joda-time:2.4` como `provided`).
- [sigct-client-web/src/main/webapp/WEB-INF/lib](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-client/sigct-client-web/src/main/webapp/WEB-INF/lib):
  - `axis.jar`, `commons-discovery-0.2.jar`, `commons-logging.jar`, `jaxrpc.jar`, `saaj.jar`, `wsdl4j.jar` (o `pom.xml` já declara `org.apache.axis:axis:1.4`, que traz essas dependências transitivamente).

### 2.2. Outras dependências e configurações fora do padrão

| Item | Onde está | Problema | Alternativa / Ação |
| :--- | :--- | :--- | :--- |
| `com.itextpdf:itextpdf:5.0.6` | `sigct-web` | Licença **AGPLv3** (exige abertura de código ou licença comercial) e conflita com `com.lowagie:itext:2.0.8` (MPL/LGPL) usado em `sigct-core`/`sigct-web`. | Avaliar migração para **OpenPDF** (`com.github.librepdf:openpdf`) ou consolidar uso em `itext:2.0.8`. |
| `commons-lang:commons-lang:20030203.000129` | `sigct-core`, `sigct-web` | Versão anômala baseada em timestamp de 2003 (pré-semver). | Migrar para `commons-lang:2.6` ou consolidar com `org.apache.commons:commons-lang3` (já presente em `sigct-core`). |
| `postgresql:postgresql:9.1-901-1.jdbc4` | `Objetos_BD` | `groupId` legado (`postgresql` em vez de `org.postgresql`) e driver muito antigo. | Alinhar com `org.postgresql:postgresql:42.2.14.jre7` (ou `42.2.x` padrão) usado nos demais módulos. |
| `http://download.java.net/maven/2` e `http://dist.wso2.org/maven2/` | `sigct`, `sigct-backend`, `sigct-client` | Repositórios HTTP puros (bloqueados no Maven 3.8.1+) e `download.java.net` descontinuado. | Remover dos `<repositories>`. |
| `org.eclipse.m2e:lifecycle-mapping:1.0.0` | `sigct-client` | Metadado específico de IDE Eclipse dentro do `pom.xml`. | Remover (não é usado em build Maven CLI/CI). |
| `junit:4.11` sem `<scope>test</scope>` | `sigct-core` | Biblioteca de teste empacotada no artefato de produção (`compile`). | Adicionar `<scope>test</scope>`. |

---

## 3. Plano de Execução Sugerido (Em Fases)

### Fase 1 — Limpeza Segura (Sem alteração de código Java)
1. Remover os JARs manuais de `WEB-INF/lib/` (`joda-time-2.4.jar` em `sigct-backend-web` ajustando o escopo no `pom.xml` para `compile` se necessário no WAR, e os 6 JARs do Axis em `sigct-client-web`).
2. Remover repositórios HTTP legados (`download.java.net`, `dist.wso2.org`), `org.eclipse.m2e:lifecycle-mapping` e `<jboss-as.skip>`.
3. Corrigir `<scope>test</scope>` do `junit` em `sigct-core` e alinhar `postgresql` em `Objetos_BD` para `org.postgresql:postgresql`.
4. Substituir artefatos `-redhat-*` e `jboss-javaee6-specs-bom` / `jboss-transaction-api` por `javax:javaee-api:6.0` e versões padrão do Maven Central.

### Fase 2 — Migração de Dependências com Pequeno Impacto
1. Trocar `org.jboss.logging.Logger` por SLF4J (`UtilLocal.java`) e remover `jboss-logging`.
2. Trocar `commons-lang:20030203.000129` por `commons-lang:2.6` (ou `commons-lang3`).
3. Avaliar substituição de `itextpdf:5.0.6` (AGPL) por OpenPDF ou `itext:2.0.8`.

### Fase 3 — Desacoplamento Profundo de JBoss (Depende do Servidor Alvo)
1. Substituir o cliente `org.jboss.resteasy.*` em `RtcService.java` / `IRtcService.java` por JAX-RS Client padrão ou `HttpClient`.
2. Remover `@TransactionTimeout` e `@SecurityDomain` (`jboss-ejb3-ext-api`) caso o sistema deixe de rodar em JBoss EAP / WildFly.
