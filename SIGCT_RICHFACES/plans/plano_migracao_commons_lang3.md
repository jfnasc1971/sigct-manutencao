# Plano: Migrar `commons-lang:20030203.000129` para `commons-lang3:3.17.0`

## Escopo Identificado
Foram encontradas exatamente **6 classes Java** em `src/` importando `org.apache.commons.lang.*`, distribuídas entre `sigct-core` e `sigct-web`.

---

## 1. Alterações nos Arquivos Java (6 classes)

| Módulo | Classe | Alteração |
| :--- | :--- | :--- |
| `sigct-core` | [AtendimentoContratacaoView.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-core/src/main/java/br/gov/caixa/sigct/entity/AtendimentoContratacaoView.java#L9) | `import org.apache.commons.lang.builder.CompareToBuilder;` → `import org.apache.commons.lang3.builder.CompareToBuilder;` |
| `sigct-web` | [DemandaBean.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/bean/DemandaBean.java#L51) | `import org.apache.commons.lang.StringUtils;` → `import org.apache.commons.lang3.StringUtils;` |
| `sigct-web` | [NoCacheFilter.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/servlet/NoCacheFilter.java#L16) | `import org.apache.commons.lang.StringUtils;` → `import org.apache.commons.lang3.StringUtils;` |
| `sigct-web` | [RichfacesPushTimeoutFilter.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/servlet/RichfacesPushTimeoutFilter.java#L18) | `import org.apache.commons.lang.StringUtils;` → `import org.apache.commons.lang3.StringUtils;` |
| `sigct-web` | [RelatorioEquipesXLS.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/relatorios/RelatorioEquipesXLS.java#L8) | Trocar `org.apache.commons.lang.time.DateUtils` por `org.apache.commons.lang3.time.DateFormatUtils` e atualizar `DateUtils.format(...)` → `DateFormatUtils.format(...)` (linhas 173 e 179). |
| `sigct-web` | [RelatorioTermosXLS.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/src/main/java/br/gov/caixa/sigct/relatorios/RelatorioTermosXLS.java#L8) | Trocar `org.apache.commons.lang.time.DateUtils` por `org.apache.commons.lang3.time.DateFormatUtils` e atualizar `DateUtils.format(...)` → `DateFormatUtils.format(...)` (linha 140; e comentários nas linhas 167 e 173). |

---

## 2. Alterações nos `pom.xml`
- **[src/Fontes/sigct/sigct-core/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-core/pom.xml)**:
  - Remover `commons-lang:commons-lang:20030203.000129` (já possui `org.apache.commons:commons-lang3:3.17.0`).
- **[src/Fontes/sigct/sigct-web/pom.xml](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct/sigct-web/pom.xml)**:
  - Substituir `commons-lang:commons-lang:20030203.000129` por `org.apache.commons:commons-lang3:3.17.0`.

---

## 3. Verificação
1. Garantir que nenhuma ocorrência de `org.apache.commons.lang.` reste em `src/Fontes`.
2. Executar `mvn -f src/Fontes/sigct/pom.xml test` e `mvn -f src/Fontes/sigct-client/pom.xml test-compile` para validar compilação, testes e empacotamento.
