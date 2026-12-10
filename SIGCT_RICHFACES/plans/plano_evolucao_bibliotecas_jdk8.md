# Plano: Evolução de Bibliotecas para as Últimas Versões Compatíveis com JDK 1.8

## 1. Viabilidade Geral e Premissa Arquitetural

**Sim, é viável evoluir a maioria das bibliotecas mantendo JDK 1.8**, mas é essencial dividir as dependências em **dois grupos**:

1. **Bibliotecas empacotadas (`compile`)**: podem ser atualizadas de forma independente no `pom.xml`, respeitando o teto de compatibilidade com **JDK 1.8**.
2. **Bibliotecas de container (`provided`)**: como `hibernate-core`, `resteasy-jaxrs`, `javaee-api` e `richfaces`, dependem diretamente do **servidor de aplicação alvo** (hoje alinhado a Java EE 6 / JBoss EAP 6). Atualizá-las no `pom.xml` sem atualizar o servidor de aplicação gera erro em runtime.

---

## 2. Matriz de Evolução (Teto JDK 1.8)

### 2.1. Onda 1 — Evolução Segura / Baixo Risco (Drop-in ou ajuste mínimo)

| Biblioteca | Versão Atual | Última p/ JDK 1.8 (aprox.) | Impacto / Observações |
| :--- | :--- | :--- | :--- |
| `com.fasterxml.jackson.core:jackson-databind` | `2.9.10.8` | `2.18.x` | Linha 2.x mantém compatibilidade com JDK 8 e corrige diversas CVEs. |
| `org.postgresql:postgresql` | `42.2.14.jre7` | `42.7.x` | Suporta JDK 8 (usar coordenada padrão sem `.jre7`). |
| `com.google.code.gson:gson` | `2.2.4` | `2.11.x` | Retrocompatível na maior parte da API. |
| `org.jsoup:jsoup` | `1.8.1` | `1.18.x` | Suporta JDK 8; API altamente estável. |
| `com.google.guava:guava` | `13.0.1` | `33.x-jre` | Usar variante `-jre` (compatível com JDK 8). Verificar eventuais métodos removidos desde a `13.0.1`. |
| `commons-io:commons-io` | `2.6` | `2.18.x` | Drop-in em JDK 8. |
| `commons-codec:commons-codec` | `1.3` | `1.17.x` | Drop-in em JDK 8. |
| `commons-dbutils:commons-dbutils` | `1.7` | `1.8.1` | Drop-in em JDK 8. |
| `commons-fileupload:commons-fileupload` | `1.2.2` | `1.5` | Teto para `javax.servlet` / JDK 8 (linha `2.x` exige Java 11+ e Jakarta). |
| `commons-beanutils:commons-beanutils` | `1.9.1` (+ `core:1.8.3`) | `1.9.4` / `1.10.x` | Remover `commons-beanutils-core:1.8.3` redundante em `sigct-core`. |
| `org.apache.commons:commons-lang3` | `3.0` | `3.17.x` | Também migrar `commons-lang:20030203.000129` para `commons-lang:2.6` ou `commons-lang3`. |
| `org.json:json` | `20180130` | `20240303` / `20250107` | Drop-in em JDK 8. |
| `org.apache.httpcomponents:httpclient` | `4.0.1` / `4.5.7` | `4.5.14` | Mesma linha 4.x (drop-in; linha `5.x` muda pacotes para `hc.client5`). |
| `joda-time:joda-time` | `2.4` | `2.13.x` | Drop-in em JDK 8 (ou migração gradual para `java.time`). |
| `ch.qos.reload4j:reload4j` (subst. `log4j:1.2.17`) | `1.2.17` | `1.2.26` | Drop-in seguro para Log4j 1.2.17 com correções de CVEs, sem mudar código. |

---

### 2.2. Onda 2 — Evolução com Refatoração Pontual de API

| Biblioteca | Versão Atual | Última p/ JDK 1.8 (aprox.) | Impacto / Observações |
| :--- | :--- | :--- | :--- |
| `io.jsonwebtoken:jjwt` | `0.9.1` | `0.12.6` | Suporta JDK 8; exige adaptar chamadas `Jwts.parser()` → `Jwts.parser().verifyWith(...)` e chaves `SecretKey`. |
| `com.thoughtworks.xstream:xstream` | `1.4.7` | `1.4.21` | Suporta JDK 8; versões ≥ `1.4.18` exigem configurar explicitamente a *allowlist* de classes permitidas. |
| `org.apache.poi:poi*` | `3.10-FINAL` | `5.3.0` / `5.4.0` | Suporta JDK 8; exige ajustes de API (constantes/enums removidos da 3.x) e troca de `poi-ooxml-schemas` por `poi-ooxml-lite`. |
| `jfree:jfreechart` | `1.0.13` | `org.jfree:jfreechart:1.5.5` | Suporta JDK 8; mudou `groupId` para `org.jfree` e teve pequenas limpezas de API. |
| `com.itextpdf:itextpdf` / `com.lowagie:itext` | `5.0.6` / `2.0.8` | `openpdf:1.3.x` / `2.0.x` | `itextpdf:5.5.13.4` é o teto 5.x (AGPL). Para licença LGPL/MPL em JDK 8, recomenda-se `com.github.librepdf:openpdf`. |
| `org.xhtmlrenderer:core-renderer` | `R8` | `flying-saucer-pdf:9.x` | Coordenada moderna do Flying Saucer compatível com JDK 8. |
| `io.swagger:swagger-jaxrs` / `swagger-core` | `1.5.7` | `1.6.14` | Última da linha Swagger 2.0 em JDK 8 (OpenAPI 3 `swagger-jaxrs2` `2.2.x` também suporta JDK 8 com novas anotações). |
| `org.slf4j:slf4j-api` + `log4j` | `1.6.3` / `1.2.17` | `slf4j:2.0.x` + `log4j2:2.24.x` | Se optar por sair do Log4j 1.x/reload4j para Log4j 2.x, exige trocar configuração (`log4j2.xml`) e bridge SLF4J. |

---

### 2.3. Onda 3 — Acopladas ao Servidor de Aplicação / Legado EOL

| Biblioteca | Versão Atual | Teto JDK 1.8 | Viabilidade / Observações |
| :--- | :--- | :--- | :--- |
| `javax:javaee-api` | `6.0` | `8.0.1` | Java EE 8 é o teto para pacotes `javax.*` em JDK 8 (Jakarta EE 9+ muda para `jakarta.*`; EE 10+ exige JDK 11+). |
| `org.hibernate:hibernate-core` | `4.2.7` / `4.2.18` | `5.6.15.Final` | **Hibernate 6+ exige JDK 11+ e `jakarta.persistence`**. Ir para `5.6.x` exige atualizar servidor (ou empacotar) e adaptar APIs depreciadas (ex.: `Criteria`). |
| `org.jboss.resteasy:resteasy-jaxrs` | `2.3.10.Final` | `3.15.x` / `4.7.x` | RESTEasy 5+ usa `jakarta.*` e 6+ exige JDK 11+. Exige refatorar `RtcService.java` (cliente `ProxyFactory` removido). |
| `org.richfaces:*` | `4.3.1` / `4.3.7` | `4.5.17.Final` | **Projeto EOL (descontinuado)**. Mesmo na `4.5.17.Final`, não há correções de segurança; evolução real requer migrar UI (ex.: PrimeFaces ou frontend separado). |
| `org.apache.axis:axis` | `1.4` | Sem evolução | **Projeto encerrado**. Substituição em JDK 8 seria JAX-WS padrão (`wsimport`) ou Apache CXF `3.6.x`. |

---

### 2.4. Plugins Maven (Teto JDK 1.8)

| Plugin | Versão Atual | Versão Recomendada (JDK 1.8) |
| :--- | :--- | :--- |
| `maven-compiler-plugin` | `3.8.1` | `3.13.0` |
| `maven-war-plugin` | `3.3.1` | `3.4.0` |
| `maven-jar-plugin` | `3.2.0` | `3.4.2` |
| `maven-resources-plugin` | `3.1.0` | `3.3.1` |
| `maven-ear-plugin` | `2.5` | `3.3.0` |
| `maven-ejb-plugin` | `2.3` | `3.2.1` |

---

## 3. Recomendação de Execução
1. **Executar Onda 1 + Plugins Maven** primeiro: alto ganho de segurança (CVEs em Jackson, PostgreSQL, FileUpload, Log4j/reload4j, Commons) com impacto mínimo no código Java.
2. **Avaliar Onda 2 por módulo**: priorizar `xstream` (`1.4.21`), `jjwt` (`0.12.6`) e `poi` (`5.x`).
3. **Alinhar Onda 3 com infraestrutura**: só atualizar Hibernate (`5.6.x`), RESTEasy (`3.x`/`4.x`) e Java EE (`8.0.1`) se o servidor de aplicação alvo suportar essas versões.
