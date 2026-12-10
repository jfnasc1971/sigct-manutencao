# Plano: Equalizar todos os `pom.xml` em `src/` para JDK 1.8

## Objetivo
Garantir que todas as 4 árvores Maven sob `src/` (e todos os 13 `pom.xml`) compilem de forma consistente com **JDK 1.8** (`source` e `target` `1.8`, encoding `UTF-8` e `maven-compiler-plugin` alinhado).

---

## Diagnóstico Atual

| Projeto | Arquivo | `source` / `target` atual | `maven-compiler-plugin` | Ação necessária |
| :--- | :--- | :--- | :--- | :--- |
| `sigct` (e 4 módulos + `service-now-client`) | [src/Fontes/sigct/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/pom.xml) | `1.8` / `1.8` | `2.3.2` | Atualizar `maven-compiler-plugin` para `3.8.1` (alinhado ao `sigct-backend`) |
| `sigct-backend` (e 2 módulos) | [src/Fontes/sigct-backend/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-backend/pom.xml) | `1.8` / `1.8` | `3.8.1` | Já conforme (sem alterações obrigatórias) |
| `sigct-client` (e 2 módulos) | [src/Fontes/sigct-client/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-client/pom.xml) | **`1.7` / `1.7`** | `2.3.2` | Alterar `maven.compiler.source` e `maven.compiler.target` para `1.8` e atualizar `maven-compiler-plugin` para `3.8.1` |
| `Objetos_BD` | [src/Objetos_BD/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Objetos_BD/pom.xml) | **Não definido** (padrão Maven) | Não definido | Adicionar `<properties>` (`1.8`, `UTF-8`) e configurar `maven-compiler-plugin` `3.8.1` |

---

## Alterações Planejadas

### 1. `src/Fontes/sigct-client/pom.xml`
- Em `<properties>` (linhas 17–18):
  - Alterar `<maven.compiler.source>1.7</maven.compiler.source>` para `1.8`.
  - Alterar `<maven.compiler.target>1.7</maven.compiler.target>` para `1.8`.
- Em `<build><pluginManagement><plugins>` (linha 39):
  - Atualizar `maven-compiler-plugin` de `2.3.2` para `3.8.1`.

### 2. `src/Objetos_BD/pom.xml`
- Adicionar bloco `<properties>` logo após `<description>`:
  ```xml
  <properties>
      <maven.compiler.source>1.8</maven.compiler.source>
      <maven.compiler.target>1.8</maven.compiler.target>
      <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>
  ```
- Em `<build><plugins>`, adicionar a declaração explícita do `maven-compiler-plugin` (`3.8.1`) usando `${maven.compiler.source}` e `${maven.compiler.target}`.

### 3. `src/Fontes/sigct/pom.xml`
- Em `<build><pluginManagement><plugins>` (linha 44):
  - Atualizar `maven-compiler-plugin` de `2.3.2` para `3.8.1` para uniformizar com `sigct-backend` e `sigct-client`.

> [!NOTE]
> Os módulos filhos (`sigct-ear`, `sigct-core`, `sigct-web`, `sigct-batch`, `service-now-client`, `sigct-backend-ear`, `sigct-backend-web`, `sigct-client-ear`, `sigct-client-web`) herdam automaticamente as propriedades e o `pluginManagement` de seus respectivos POMs pais, não precisando de edição individual.

---

## Verificação Pós-Edição
1. Conferir os diffs nos 3 arquivos alterados.
2. Validar a resolução efetiva do Maven (`mvn help:effective-pom` ou compilação `mvn test-compile` / `mvn compile`) em cada árvore (`sigct`, `sigct-backend`, `sigct-client`, `Objetos_BD`), observando eventuais bloqueios de ambiente (ex.: repositórios HTTP em Maven 3.8+ ou caminhos `\` no `sigct-batch` em Linux).
