# Análise: O Acoplamento ao RichFaces é um Problema?

**Depende do horizonte de tempo, mas na forma atual ele traz riscos concretos em dois níveis:**

---

## 1. Nível Imediato (CSS e Migração `4.3.7` → `4.5.17.Final`)
Estilizar classes `.rf-*` é o mecanismo oficial do RichFaces, portanto **usar `.rf-*` no CSS não é o problema principal**. O problema real em [css/styles.css](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/webapp/css/styles.css) é **como** isso foi feito:
- **Seletores presos a IDs completos do DOM JSF/RichFaces:** exemplos como `div#panelOs_content form#formOS span#etapasP table#gridEtapasOut table.rf-dt` e `div#tab_vincula_perfil_user_modulo table.rf-tab-hdr-tabs`. Qualquer ajuste de `id`, troca de container (`h:form`, `a4j:region`) ou mudança sutil de markup na `4.5.17.Final` quebra o layout.
- **134 usos de `!important`:** usados para sobrescrever o *skin* `classic` do RichFaces, dificultando manutenção e causando efeitos colaterais entre telas.

> **Conclusão de curto prazo:** Se o sistema continuar em RichFaces `4.5.17.Final`, o acoplamento a `.rf-*` é aceitável, mas o acoplamento a **IDs hardcoded + `!important`** deve ser corrigido nas telas que apresentarem quebra visual.

---

## 2. Nível Estratégico (Projeto em EOL e Evolução Futura)
O RichFaces foi **descontinuado em 2016** (`4.5.17.Final` é a última versão). Isso torna o acoplamento profundo um risco de médio/longo prazo:
- **Sem correções de segurança ou suporte a Jakarta EE / JDKs recentes:** RichFaces 4.5 não recebe patches de CVE e não suporta Jakarta Faces (`jakarta.faces.*`).
- **Superfície de acoplamento alta no SIGCT:**
  - **CSS:** 73 seletores `.rf-*` + 136 `!important` (`styles.css` + `equipesEspecializado/styles.css`).
  - **XHTML:** 599 páginas com **4.271 tags `<rich:*>`** e **3.679 `<a4j:*>`** + **1.595 ELs `#{rich:...}`**.
  - **Java:** 21 classes em `sigct-web` importando `org.richfaces.*` (`SortOrder`, `UIDataScroller`, `UICalendar`, `UITree`, `FileUploadEvent`, `UploadedFile`, `TreeNodeImpl` e `org.richfaces.json.*`).

---

## 3. Plano de Mitigação Incremental (Sem Reescrever Tudo)

| Prazo | Foco | Ação Prática |
| :--- | :--- | :--- |
| **Curto prazo** | **CSS (`styles.css`)** | Trocar seletores por ID (`#panelOs_content`, `#formOS`, `#gridEtapasOut`) por classes explícitas (`styleClass="..."`) nos `.xhtml` e reduzir `!important`. |
| **Médio prazo** | **Java (`sigct-web`)** | Substituir `org.richfaces.json.*` nos 4 beans (`DemandaBean`, `HistoricoBean`, `PainelEquipeAcionamentoBean`, `PainelEquipeSprintBean`) por `org.json` ou `Gson` (já no projeto). |
| **Longo prazo** | **Novas telas / Evolução** | Evitar adicionar novos `<rich:*>`/`<a4j:*>` em funcionalidades novas (preferir JSF padrão `<h:*>`/`<f:ajax>`, PrimeFaces ou APIs REST no `sigct-backend` + SPA). |
