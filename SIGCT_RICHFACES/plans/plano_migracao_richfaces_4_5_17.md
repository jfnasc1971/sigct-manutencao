# Plano: Migração para a Última Versão do RichFaces (`4.5.17.Final`)

## 1. Qual é a última versão disponível?
A última versão final oficial do RichFaces é a **`4.5.17.Final`** (lançada antes de o projeto entrar em EOL em 2016; houve um branch experimental `5.0.0.Alpha3` que nunca chegou a versão final).
- Suporta **JDK 1.8** e **JSF 2.1 / 2.2**.
- Atualmente o projeto usa `4.3.7.Final` em `sigct` (`sigct-web`) e `4.3.1.Final` declarada no BOM de `sigct-backend` e `sigct-client` (sem dependência direta nos WARs deles).

---

## 2. O que precisa ser alterado para migrar (`4.3.7.Final` → `4.5.17.Final`)

### 2.1. Arquivos `pom.xml` (Mudança obrigatória na estrutura de artefatos)
No RichFaces **4.5.x**, os artefatos modulares da 4.3 (`richfaces-components-ui` e `richfaces-core-impl`) foram reorganizados:
- **[src/Fontes/sigct/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/pom.xml)**:
  - Atualizar `<richfaces.version>` de `4.3.7.Final` para `4.5.17.Final`.
  - (Opcional, para uniformidade) atualizar `<richfaces.version>` em `sigct-backend/pom.xml` e `sigct-client/pom.xml` ou remover o `richfaces-bom` deles já que não usam RichFaces.
- **[src/Fontes/sigct/sigct-web/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/pom.xml)**:
  - Substituir `org.richfaces.ui:richfaces-components-ui` e `org.richfaces.core:richfaces-core-impl` pelos novos artefatos do RichFaces 4.5:
    - `org.richfaces:richfaces` (agregador) **ou** `org.richfaces:richfaces-core`, `org.richfaces:richfaces-a4j` e `org.richfaces:richfaces-rich`.

### 2.2. `web.xml` ([src/Fontes/sigct/sigct-web/src/main/webapp/WEB-INF/web.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/WEB-INF/web.xml))
Atualmente o `web.xml` configura (linhas 12–24):
- `org.richfaces.enableControlSkinning` (mantido no 4.5)
- `org.richfaces.skin` (mantido no 4.5)
- `org.richfaces.resourceMapping.enabled` e `org.richfaces.resourceMapping.packedStages`:
  - No RichFaces **4.5**, o mapeamento/otimização de recursos foi renomeado para `org.richfaces.resourceOptimization.enabled` (e `resourceOptimization.compressionStages` / `packedStages`). É necessário revisar esses parâmetros no `web.xml`.

### 2.3. Código Java (21 classes em `sigct-web`)
Os pacotes `org.richfaces.component.*`, `org.richfaces.event.*` e `org.richfaces.model.*` permanecem compatíveis na 4.5.x, mas vale atenção especial a:
- **`org.richfaces.json.*`** (`JSONArray`, `JSONException`, `JSONObject`) usado em 4 beans:
  - `DemandaBean.java`, `HistoricoBean.java`, `PainelEquipeAcionamentoBean.java`, `PainelEquipeSprintBean.java`.
  - Caso algum pacote interno de JSON mude ou deixe de ser exposto no 4.5, recomenda-se trocar para `org.json.*` (já presente no projeto em `20240303`) ou `com.google.code.gson.*` (`2.11.0`).
- **Componentes/eventos JSF**:
  - `SortOrder`, `UIDataScroller`, `UICalendar`, `UITree`, `TreeSelectionChangeEvent`, `FileUploadEvent`, `UploadedFile`, `OptionTreeNode` (`TreeNodeImpl`) — validar compilação e comportamento em runtime (principalmente `FileUploadEvent`/`UploadedFile` no `GerenciaMovimentacaoTermosBean` e `RtcBean`, e `UITree` no `ParametrizacaoContratoBean` e `ParametrizacaoSistemaBean`).

### 2.4. Páginas XHTML e JavaScript (`sigct-web/src/main/webapp/`)
Foram identificadas **4.271 ocorrências de `<rich:*>`** e **3.679 ocorrências de `<a4j:*>`**:
- Os namespaces (`http://richfaces.org/rich` e `http://richfaces.org/a4j`) e as tags são preservados na 4.5.x.
- **Ponto crítico de regressão visual/JS**: o RichFaces 4.5 atualizou a versão embarcada do **jQuery** (para 1.11.x) e corrigiu seletores/CSS dos componentes (`rich:popupPanel`, `rich:dataTable`, `rich:extendedDataTable`, `rich:calendar`, `rich:fileUpload`). Scripts JS customizados em `.xhtml`/`.js` que dependam de APIs antigas do jQuery (ex.: `.live()`, `.browser`) ou de seletores internos do RichFaces 4.3 precisarão de revisão em testes funcionais.
- Verificar o `RichfacesPushTimeoutFilter.java` caso haja uso de `a4j:push` / Atmosphere (na 4.5 a integração com Atmosphere foi atualizada).

---

## 3. Passos Recomendados para Execução
1. Atualizar `richfaces.version` para `4.5.17.Final` em `sigct/pom.xml` e ajustar as coordenadas em `sigct-web/pom.xml`.
2. Compilar `sigct-web` com Maven para verificar imediatamente se todos os imports `org.richfaces.*` compilam sem alteração.
3. Ajustar `web.xml` (`resourceOptimization.enabled`).
4. Implantar o `sigct.ear` em ambiente de homologação e testar fluxos críticos de UI (tabelas com ordenação/paginação, upload de arquivos, árvores `rich:tree`, calendários e popups).
