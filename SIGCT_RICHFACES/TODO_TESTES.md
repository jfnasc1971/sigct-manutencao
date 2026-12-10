# TODO — Testes em `localhost` e Habilitação do `chrome_devtools`

## 1. Habilitar o MCP `chrome_devtools` no Antigravity

1. **Plugin Chrome DevTools:**
   - Instalar/habilitar o plugin oficial **Chrome DevTools** (`antigravity-plugins-official/plugin/chrome-devtools-plugin`) em **Skills & Customizations → Plugins**.
2. **Remote Debugging no Google Chrome (Linux):**
   - Acessar `chrome://inspect/#remote-debugging` no Chrome e ativar o debugging remoto **ou** iniciar o Chrome com:
     ```bash
     google-chrome --remote-debugging-port=9222
     ```
   - Verificar se o arquivo `DevToolsActivePort` foi gerado no perfil padrão (`~/.config/google-chrome/`).
   - Garantir que a porta configurada esteja aberta e sem múltiplos processos do Chrome disputando a mesma porta (caso ocorra erro de conexão, fechar todas as instâncias do Chrome e reabrir).
3. **Permissão no Antigravity:**
   - Conferir em **Settings → Browser Allowlist** se `localhost` / `127.0.0.1` está permitido.

---

## 2. Roteiro de Testes na Aplicação (`http://localhost:8080/sigct/login.jsf`)

### 2.1. Validação Inicial (`template.xhtml` + RichFaces `4.5.17.Final`)
- Abrir `http://localhost:8080/sigct/login.jsf` e fazer login.
- Abrir o DevTools (`F12`) → aba **Console** e **Network**:
  - Confirmar ausência de erros de JavaScript (`TypeError: Cannot read properties of undefined (reading 'msie')`, `$(...).maskMoney is not a function`, `$(...).mask is not a function`, `.live is not a function`).
  - Confirmar carregamento bem-sucedido de `org.richfaces/jquery.js`, `js/jquery-compat-migrate.js`, `js/jquery-ui.min.js`, `js/mascaras.js`, `js/jquery.maskMoney.js` e `js/sigct-util.js` (HTTP 200).
  - Confirmar ausência de falhas HTTP 4xx/5xx em recursos estáticos e requisições AJAX.

### 2.2. Testes a partir de **Equipes** (`view/equipes/`)
- Navegar pelo menu até **Equipes** e testar:
  - Listagem, filtros de pesquisa e ordenação/paginação (`<rich:dataTable>`, `<rich:dataScroller>`).
  - Abertura e fechamento de modais (`<rich:popupPanel>` / `#{rich:component(...)}.show()` / `.hide()`).
  - Seletores de data (`<rich:calendar>`) e listas de seleção (`<rich:pickList>`).
  - Máscaras monetárias/numéricas (`maskMoney` / `mascaras.js`).
  - Ações AJAX (`<a4j:commandButton>`, `<a4j:commandLink>`, `<a4j:ajax>`, `<a4j:jsFunction>`).

### 2.3. Pontos Críticos Adicionais (RichFaces `4.5.17.Final`)
- **`<rich:fileUpload>`:** testar em `view/gerenciaMovimentacaoTermos/consulta_termos_movimentacao.xhtml` e `view/solicitacao/prepare_enviar_rtc.xhtml`.
- **`<rich:tree>`:** testar em `view/parametrizacaoContrato/parametrizacao_contrato.xhtml`, `vincula_servico_grupo_contrato.xhtml` e `view/parametrizacaoSistema/parametrizacao_sistema.xhtml`.
