# Análise dos Arquivos `.css` — Problemas e Melhorias

Foram identificados **23 arquivos `.css`** em `src/` (fora de `target/`), totalizando **11.801 linhas** (22 em `sigct-web` e 1 em `sigct-backend-web`).

---

## 1. Inventário Resumido

| Categoria | Arquivos | Linhas | Observações |
| :--- | :---: | :---: | :--- |
| **Globais (`sigct-web/css/`)** | `theme.css`, `styles.css`, `autocomplete.css`, `colorbox.css`, `desktop.css` | 2.673 | `theme.css` e `styles.css` são carregados em todas as páginas via `template.xhtml`. |
| **Desktop (`sigct-web/css/desktop/`)** | `desktop.css`, `jquery-ui.css`, `jquery.contextMenu.css` | 1.074 | Coexistem com `css/desktop.css`. |
| **Específicos de views (`sigct-web/view/`)** | `equipesEspecializado/styles.css`, `teste/styles.css`, `gerenciaMovimentacaoTermos.css`, `autorizaMovimentacaoTermos.css`, `emiteRateioCustos.css`, `emiteRelatorioDistribuicaoCustos.css` | 253 | Há duplicação exata e fragmentação fora de `css/`. |
| **Portal (`sigct-web/portal/resources/css/`)** | `bootstrap.css`, `bootstrap.min.css`, `bootstrap-responsive.css`, `select.css`, `bootstrap-select.css`, `ng-table.css`, `pad.css` | 7.715 | Stack Bootstrap 2.x + AngularJS (`ng-table`, `select.css`). |
| **Chatbot / Backend** | `chatbot/swagger-ui.css` (`sigct-web`), `css/main.css` (`sigct-backend-web`) | 86 | Estilos isolados de Swagger UI e backend. |

---

## 2. Problemas Identificados

### 2.1. URLs Quebradas (Geram HTTP 404 em runtime)
Foram detectadas dezenas de referências `url(...)` apontando para imagens inexistentes em `sigct-web`:
- **`css/colorbox.css` (13 URLs):** `../images/overlay.png`, `controls.png`, `border.png`, `loading_background.png`, `loading.gif`.
- **`css/desktop.css`:** `../../shared/icons/fam/add.gif`, `plugin.gif`, `delete.gif`, `user.gif`, `user_add.gif`, `user_delete.gif`, `connect.gif`, `../../shared/icons/save.gif` (resquícios de ExtJS).
- **`css/desktop/jquery.contextMenu.css` (6 URLs):** `../images/page_white_edit.png`, `cut.png`, `page_white_copy.png`, `page_white_paste.png`, `page_white_delete.png`, `door.png`.
- **`css/desktop/desktop.css`:** `../images/desktop/gui/bar_bottom.png`.
- **`css/autocomplete.css`:** `autocomplete.gif`.

### 2.2. Excesso de `!important` e Acoplamento Frágil ao RichFaces (`css/styles.css`)
- **`css/styles.css`** concentra **134 ocorrências de `!important`** e **72 seletores `.rf-*`** (além de `view/equipesEspecializado/styles.css` com 2 `!important` e 1 `.rf-*`).
- Diversos seletores dependem de **IDs completos de componentes JSF/RichFaces**, como:
  - `div#panelOs_content form#formOS span#etapasP table#gridEtapasOut table.rf-dt ...`
  - `div#tab_vincula_perfil_user_modulo table.rf-tab-hdr-tabs ...`
- **Risco:** qualquer alteração de ID no `.xhtml`, mudança de container (`a4j:region` / `h:form`) ou variação de markup entre RichFaces `4.3.7` e `4.5.17.Final` quebra silenciosamente o layout.

### 2.3. Arquivos Duplicados e Fragmentados
- **Duplicação exata:** `view/emiteRateioCustos/emiteRateioCustos.css` e `view/emiteRelatorioDistribuicaoCustos/emiteRelatorioDistribuicaoCustos.css` têm conteúdo **idêntico** (MD5 `3a007c798c32eff600c53588b22ef6ef`).
- **Quase duplicados:** `view/gerenciaMovimentacaoTermos/gerenciaMovimentacaoTermos.css` e `view/autorizaMovimentacaoTermos/autorizaMovimentacaoTermos.css` (~50 linhas cada).
- **Redundância no portal:** `bootstrap.css` (5.785 linhas) e `bootstrap.min.css` (6 linhas) na mesma pasta, além de `css/desktop.css` e `css/desktop/desktop.css`.

### 2.4. Hacks Legados de Internet Explorer (IE6–IE8)
- Presença de `DXImageTransform`, `expression(...)`, `*zoom`, `*display` em `colorbox.css` (8), `desktop.css` (5), `bootstrap*.css` (5 cada), `select.css` (5) e `swagger-ui.css` (1) — código morto que gera avisos no parser CSS de navegadores modernos.

### 2.5. Ausência de Variáveis CSS e Design System Centralizado
- Cores, bordas e tipografia da Caixa estão repetidas literalmente ao longo de `theme.css` (377 linhas) e `styles.css` (1.837 linhas), dificultando ajustes globais de tema ou responsividade.

---

## 3. Plano de Melhorias Recomendado

1. **Limpeza rápida (baixo risco):**
   - Consolidar `emiteRateioCustos.css` e `emiteRelatorioDistribuicaoCustos.css` (e avaliar `gerenciaMovimentacaoTermos.css` / `autorizaMovimentacaoTermos.css`) em um CSS compartilhado.
   - Verificar se `css/desktop.css`, `css/desktop/*` e `css/colorbox.css` ainda são referenciados em alguma `.xhtml`; se não forem, removê-los (eliminando os 404s de imagens inexistentes) ou corrigir os caminhos de `url(...)` caso estejam ativos.
2. **Estabilização para RichFaces `4.5.17.Final`:**
   - Substituir seletores baseados em IDs (`#panelOs_content`, `#formOS`, `#gridEtapasOut`) por **classes CSS explícitas** (`styleClass="..."`) nos componentes `.xhtml`.
   - Reduzir gradualmente os `134` usos de `!important` em `styles.css` ajustando a ordem/especificidade dos seletores.
3. **Modernização gradual:**
   - Introduzir variáveis CSS (`:root { --cor-primaria: ...; }`) em `theme.css` para paleta de cores e espaçamentos.
   - Remover hacks de IE6/IE7 (`*zoom`, `expression(...)`, `DXImageTransform`) dos CSS próprios.
