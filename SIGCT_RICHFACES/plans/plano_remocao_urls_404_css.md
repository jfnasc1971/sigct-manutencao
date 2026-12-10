# Plano: Remoção de URLs Quebradas (404) nos Arquivos `.css`

**Sim, podem ser removidas com segurança** — nenhuma das imagens referenciadas (`overlay.png`, `controls.png`, `bar_bottom.png`, `page_white_edit.png`, `autocomplete.gif`, `shared/icons/...`) existe em `src/Fontes/sigct/sigct-web/src/main/webapp/`.

A verificação de referências mostrou dois grupos distintos:

---

## 1. Arquivos CSS Órfãos (Sem uso em páginas ativas)
Não possuem referências em produção (ou apenas em rascunho/backup):
- [css/colorbox.css](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/css/colorbox.css) — **0 referências** (13 URLs 404).
- [css/autocomplete.css](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/css/autocomplete.css) — **0 referências** (1 URL 404).
- [css/desktop.css](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/css/desktop.css) — referenciado apenas em `index_.xhtml` (cópia antiga de `index.xhtml`); contém URLs `../../shared/icons/...` de ExtJS.

**Ação:** Remover as declarações `url(...)` quebradas (ou excluir esses 3 arquivos CSS órfãos se não houver dependência externa). *Recomendação conservadora:* limpar as `url(...)` quebradas agora ou remover apenas `colorbox.css` e `autocomplete.css`.

---

## 2. Arquivos CSS Ativos (`index.xhtml` e `view/demanda/consultadireta.xhtml`)
São carregados em páginas reais:
- [css/desktop/desktop.css](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/css/desktop/desktop.css):
  - **1 URL quebrada:** `../images/desktop/gui/bar_bottom.png`.
  - **Ação:** Remover apenas o `url(../images/desktop/gui/bar_bottom.png)` da regra CSS (mantendo cor de fundo/altura da barra).
- [css/desktop/jquery.contextMenu.css](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/css/desktop/jquery.contextMenu.css):
  - **6 URLs quebradas:** `../images/page_white_edit.png`, `cut.png`, `page_white_copy.png`, `page_white_paste.png`, `page_white_delete.png`, `door.png`.
  - **Ação:** Remover apenas as propriedades `background-image: url(...)` dessas 6 classes de ícone, preservando o layout/espaçamento dos itens de menu e eliminando os 404s.

---

## 3. Verificação
- Reexecutar a verificação de `url(...)` em `sigct-web/src/main/webapp/**/*.css` confirmando **0 URLs quebradas** nos CSS ativos.
