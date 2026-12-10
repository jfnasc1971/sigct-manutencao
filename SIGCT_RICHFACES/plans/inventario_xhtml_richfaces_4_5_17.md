# Inventário de Páginas `.xhtml` e Riscos no RichFaces `4.5.17.Final`

## 1. Inventário Geral de Arquivos `.xhtml`

Foram identificados **599 arquivos `.xhtml`** em `src/` (fora de `target/`):
- **598** em `src/Fontes/sigct/sigct-web/src/main/webapp/`
- **1** em `src/Fontes/sigct/sigct-web/src/main/resources/`

### Distribuição por módulo/pasta (`webapp/`)
| Diretório | Qtd | Diretório | Qtd |
| :--- | :---: | :--- | :---: |
| `view/equipes` | 113 | `view/repactuacao` | 10 |
| `view/parametrizacaoSistema` | 79 | `view/emiteRateioCustos` | 9 |
| `view/demanda` | 57 | `view/autorizaMovimentacaoTermos` | 9 |
| `view/relatorio` | 37 | `view/relatorioGmod` | 8 |
| `view/parametrizacaoContrato` | 27 | `view/amostras` | 8 |
| `view/termos` | 21 | `view/teste` / `view/encarteiramento` | 6 cada |
| `view/equipesEspecializado` | 20 | `view/painelAprovacaoContratacao` / `view/contrato` | 5 cada |
| `view/indicadores` | 17 | `layout/` (template, topo, rodapé, mensagens, assistente) | 5 |
| `view/gerenciaMovimentacaoTermos` | 15 | `login*.xhtml`, `index*.xhtml`, `error.xhtml`, `500.xhtml` | 9 |
| `view/faturamento` | 13 | `portal/` | 3 |
| `view/op` | 12 | `release_notes_*.xhtml` + demais subpastas (`<= 4` cada) | ~125 |

---

## 2. Inventário de Tags RichFaces / A4J Utilizadas

Total de ocorrências de componentes e EL functions:

| Tag / Expressão | Ocorrências | Tag / Expressão | Ocorrências |
| :--- | :---: | :--- | :---: |
| `<rich:column>` | 2.586 | `<a4j:jsFunction>` | 116 |
| `<a4j:commandButton>` | 1.860 | `<a4j:repeat>` | 111 |
| `#{rich:...}` (EL functions) | 1.595 | `<rich:columnGroup>` | 44 |
| `<a4j:commandLink>` | 522 | `<rich:treeNode>` | 11 |
| `<a4j:outputPanel>` | 475 | `<rich:menuItem>` | 10 |
| `<rich:popupPanel>` | 418 | `<rich:contextMenu>` | 7 |
| `<a4j:ajax>` | 380 | `<a4j:status>` | 4 |
| `<rich:panel>` | 352 | `<rich:tree>` | 3 |
| `<rich:dataTable>` | 339 | `<rich:fileUpload>` | 2 |
| `<a4j:region>` | 209 | `<a4j:mediaOutput>` | 2 |
| `<rich:dataScroller>` | 191 | `<rich:messages>` | 1 |
| `<rich:calendar>` | 182 | `<rich:collapsibleSubTable>` | 1 |
| `<rich:pickList>` | 124 | | |

---

## 3. Possíveis Problemas com RichFaces `4.5.17.Final`

### 3.1. Crítico — Conflito de jQuery (`1.8.3` manual vs `1.11.x` do RichFaces 4.5)
> [!CAUTION]
> **Causa provável de falha generalizada nas páginas após atualizar para `4.5.17.Final`:**
> O template principal [layout/template.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/layout/template.xhtml#L10-L13) carrega manualmente `jquery-1.8.3.min.js`, `jquery-ui.min.js` (v1.8.13) e `jquery.maskMoney.js`, além de páginas que carregam `jquery.mask.js`.
> O RichFaces `4.5.17.Final` injeta seu próprio **jQuery `1.11.x`**, que:
> 1. **Sobrescreve `window.$` / `window.jQuery`**, fazendo desaparecer plugins registrados anteriormente (`$(...).maskMoney is not a function`, `$(...).mask is not a function`).
> 2. **Removeu APIs antigas** (`$.browser`, `.live()`, `.die()`, `.curCSS`) usadas diretamente por `js/jquery.maskMoney.js`, `js/jquery.colorbox.js` e `js/jquery-ui.min.js` (v1.8.13), gerando erros JavaScript em praticamente todas as telas baseadas em `template.xhtml`.

**Correção recomendada:**
- Remover a carga duplicada de `jquery-1.8.3.min.js` do `template.xhtml` (ou usar `jQuery.noConflict()` / `h:outputScript` ordenado) e atualizar `jquery-ui`, `jquery.maskMoney.js` e `jquery.colorbox.js` para versões compatíveis com jQuery 1.11+ (ou adicionar `jquery-migrate-1.2.1.min.js` como mitigação imediata para restaurar `$.browser` e `.live()`).

### 3.2. Alto — Componentes com Mudanças Comportamentais na Série 4.5
1. **`<rich:fileUpload>` (2 páginas):**
   - [consulta_termos_movimentacao.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/view/gerenciaMovimentacaoTermos/consulta_termos_movimentacao.xhtml) e [prepare_enviar_rtc.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/view/solicitacao/prepare_enviar_rtc.xhtml).
   - Na 4.5.x, o upload foi reescrito (remoção do modo Flash, novo tratamento de multipart). Testar envio de arquivo e `FileUploadEvent`.
2. **`<rich:tree>` e `<rich:treeNode>` (3 páginas):**
   - [parametrizacao_contrato.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/view/parametrizacaoContrato/parametrizacao_contrato.xhtml), [vincula_servico_grupo_contrato.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/view/parametrizacaoContrato/painel/vincula_servico_grupo_contrato.xhtml), [parametrizacao_sistema.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/view/parametrizacaoSistema/parametrizacao_sistema.xhtml).
   - Validar expansão AJAX (`toggleType`), seleção (`selectionType`) e `OptionTreeNode`.
3. **`<rich:popupPanel>` (418 ocorrências) + `#{rich:component(...)}` (1.595 ocorrências):**
   - Mudanças em `domElementAttachment`, posicionamento/scroll, `zindex` e chamadas JS `.show()`/`.hide()` quando há erro JS prévio na página.
4. **`<rich:pickList>` (124 ocorrências) e `<rich:calendar>` (182 ocorrências):**
   - Validar layout CSS (skinning), botões de transferência no `pickList` e `datePattern` / `onchanged` no `calendar`.
5. **`<rich:dataTable>` (339) + `<rich:dataScroller>` (191):**
   - Validar ordenação (`SortOrder`), paginação AJAX e `render`/`execute` dentro de `<a4j:region>`.

### 3.3. Médio — Outros Pontos Identificados
- **Arquivos `.xhtml` com caracteres/encoding binário:** `solicita_preco_diferenciado.xhtml`, `solicita_compressao_prazo.xhtml` e `registrar_nova_os.xhtml` (em `view/demanda/painel/`) foram detectados como binários pelo `grep` — verificar encoding UTF-8.
- **Páginas `login*.xhtml`:** carregam `jquery-1.8.3.min.js` manualmente; se usarem `<rich:*>` ou `<a4j:*>`, aplicam-se os mesmos cuidados do item 3.1.
- **`web.xml` (`resourceOptimization.enabled`):** caso a minificação/empacotamento automático de recursos da 4.5 cause erro de script em alguma tela, testar temporariamente `org.richfaces.resourceOptimization.enabled = false` para isolar se o problema é de empacotamento ou de JS.
