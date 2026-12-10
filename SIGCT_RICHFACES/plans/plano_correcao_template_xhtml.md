# Plano: Correção do `template.xhtml` para RichFaces `4.5.17.Final`

## 1. Diagnóstico ([layout/template.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/layout/template.xhtml#L6-L16))

Atualmente, o `<h:head>` de `template.xhtml` carrega:
1. `js/jquery-1.8.3.min.js`
2. `js/jquery-ui.min.js` (v1.8.13 — usa `$.browser`, `$.curCSS`, `.andSelf()`)
3. `js/mascaras.js`
4. `js/jquery.maskMoney.js` (usa `$.browser.msie` e `$.browser.mozilla`)
5. `js/sigct-util.js?v=4.37.1`

Quando o RichFaces `4.5.17.Final` injeta seu próprio **`jquery.js` (`1.11.x`)** no `<h:head>`:
- **Sobrescreve `window.$` e `window.jQuery`**, fazendo com que os plugins registrados no `1.8.3` (`maskMoney`, `jquery-ui`, `mask` nas páginas filhas) desapareçam (`TypeError: $(...).maskMoney is not a function`).
- **Se os plugins rodarem sobre o `1.11.x`**, quebram porque o jQuery `1.11.x` removeu `$.browser`, `.live()`, `.die()` e `$.curCSS`.

---

## 2. Alterações Planejadas (Abordagem Segura para Testes Imediatos)

### Passo 1 — Remover `jquery-1.8.3.min.js` e usar o jQuery do RichFaces (`1.11.x`)
- Em [layout/template.xhtml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/layout/template.xhtml):
  - Remover `<script type="text/javascript" src="#{request.contextPath}/js/jquery-1.8.3.min.js"></script>`.
  - Declarar `<h:outputScript library="org.richfaces" name="jquery.js" target="head" />` (ou garantir que o RichFaces carregue o `jquery.js` antes dos scripts customizados).

### Passo 2 — Restaurar APIs legadas (`$.browser`, `.live()`, `$.curCSS`) para os plugins existentes
- Adicionar um shim de compatibilidade leve (`js/jquery-compat-migrate.js` ou `jquery-migrate`) **logo após** o jQuery do RichFaces e **antes** de `jquery-ui.min.js` e `jquery.maskMoney.js`, definindo `jQuery.browser` / `$.curCSS` (ou usando `jquery-migrate-1.2.1.min.js`), evitando ter que reescrever `jquery-ui.min.js`, `jquery.maskMoney.js` e `jquery.colorbox.js` neste primeiro momento.

### Passo 3 — Garantir ordem de carregamento dos scripts
- Mover os `<script>` dos plugins (`jquery-ui.min.js`, `mascaras.js`, `jquery.maskMoney.js`, `sigct-util.js`) para **depois** do jQuery do RichFaces (no final do `<h:head>` após `<h:outputScript>` ou no início/fim de `<h:body>`), garantindo que nenhuma carga tardia de `jquery.js` sobrescreva `$.fn.maskMoney`, `$.fn.mask` ou `$.ui`.

### Passo 4 — Verificação e empacotamento
1. Verificar também se `login.xhtml`, `login_des.xhtml`, `login_prod.xhtml` e `logine.xhtml` precisam do mesmo ajuste.
2. Rodar `mvn -f src/Fontes/sigct/pom.xml clean install` para gerar o novo `sigct.ear` e validar em `localhost` (console JS sem erros de `$` / `maskMoney` / `browser`).
