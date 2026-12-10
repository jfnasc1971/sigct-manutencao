# Plano: Corrigir Avisos de `varargs` (`inexact argument type`)

## Diagnóstico
A compilação com `-Xlint:varargs` nos 5 projetos Maven identificou exatamente **22 ocorrências**, todas em **4 classes** de `sigct-web` (`br/gov/caixa/sigct/bean/`), ao chamar o método `mensagem(String, Object...)`:

| Arquivo | Qtd | Linhas | Causa |
| :--- | :---: | :--- | :--- |
| [BaseBean.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/bean/BaseBean.java) | 1 | `107` | Passa `null` sem cast para `Object[]` |
| [SolicitacaoBean.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/bean/SolicitacaoBean.java) | 1 | `65` | Passa `null` sem cast para `Object[]` |
| [DemandaBean.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/bean/DemandaBean.java) | 16 | `6317, 6377, 8348, 8934, 9723, 9894, 9953, 10194, 10939, 10942, 10962, 11289, 11292, 11299, 11602, 11617` | Passam `null` sem cast para `Object[]` |
| [CarteiraSiteBean.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/bean/CarteiraSiteBean.java) | 4 | `512, 524, 619, 631` | Passa `String[] parametros` para parâmetro `Object...` |

---

## Alterações Planejadas
1. **`BaseBean.java`, `SolicitacaoBean.java`, `DemandaBean.java` (18 ocorrências):**
   - Substituir o último argumento `null` por `(Object[]) null` nas chamadas `mensagem(..., null)` (preservando exatamente a semântica atual de runtime).
2. **`CarteiraSiteBean.java` (4 ocorrências):**
   - Alterar o tipo da variável local `parametros` de `String[]` para `Object[]` (ou aplicar `(Object[]) parametros`) nos dois métodos onde `MA189`/`MA190` são passados para `mensagem(...)`.

---

## Verificação
- Executar `mvn -f src/Fontes/sigct/pom.xml clean test-compile -Dmaven.compiler.compilerArgument=-Xlint:varargs` e confirmar **0 ocorrências** de `inexact argument type`.
