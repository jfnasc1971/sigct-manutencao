# Plano: Tratar Prioridade Alta — APIs `marked for removal`

## Escopo
Eliminar todas as **118 ocorrências** em **39 arquivos `.java`** reportadas pelo `javac` com `deprecated and marked for removal`.

---

## 1. `javax.security.cert.X509Certificate` (1 arquivo, 3 avisos)
- **Arquivo:** [OrdemServicoUtil.java](file:///projetos/caixa/sigct/manutencao/SIGCT_RICHFACES/src/Fontes/sigct-backend/sigct-backend-web/src/main/java/br/gov/caixa/sigct/rest/OrdemServicoUtil.java#L81-L103)
- **Ação:** O `X509TrustManager` anônimo em `disableSSLValidation()` já implementa os métodos obrigatórios da interface usando `java.security.cert.X509Certificate[]` (linhas 94–102). Remover o `import javax.security.cert.X509Certificate;` (linha 17) e as duas sobrecargas mortas nas linhas 86–92.

---

## 2. Construtores de Wrappers `new Long/Integer/Double/Boolean(...)` (38 arquivos, 115 avisos)
Substituir mecanicamente por `*.valueOf(...)` (100% compatível com JDK 1.8 e semanticamente equivalente, evitando alocação desnecessária):
- `new Long(...)` → `Long.valueOf(...)` (**107** ocorrências: 84 `long`, 23 `String`)
- `new Integer(...)` → `Integer.valueOf(...)` (**5** ocorrências: 3 `int`, 2 `String`)
- `new Double(...)` → `Double.valueOf(...)` (**2** ocorrências)
- `new Boolean(...)` → `Boolean.valueOf(...)` (**1** ocorrência)

### Arquivos afetados por módulo
- **`sigct-backend-web` (3 arquivos):**
  - `Pendencias.java` (1)
  - `SolicitacaoAtualizacaoService.java` (1)
  - `RtcService.java` (1)
- **`sigct-client-web` (2 arquivos):**
  - `BaseService.java` (1)
  - `SigctService.java` (1)
- **`sigct-core` (26 arquivos):**
  - `TipoServicoNode.java` (2), `AusenciaExtraordinarioDTO.java` (2), `AvaliacaoContratadaDTO.java` (1), `RelatorioPainelAtendimentoDTO.java` (1), `ExcucaoFinanceiraContrato.java` (1), `Fatura.java` (1), `FormaContrato.java` (4), `HistoricoView.java` (1), `Util.java` (1).
  - **17 Enums (`enumeration/Acao*Enum.java`, 49 ocorrências):** `AcaoCarteiraEnum`, `AcaoCarteiraModuloEnum`, `AcaoCarteiraSiteEnum`, `AcaoCodigoSitioEnum`, `AcaoContratoEnum`, `AcaoFormaContratoEnum`, `AcaoFormaEtapaEnum`, `AcaoFornecedorEnum`, `AcaoGrupoContratoEnum`, `AcaoGrupoIndicadorEnum`, `AcaoModuloEnum`, `AcaoServicoFormaEnum`, `AcaoSistemaEnum`, `AcaoTipoCategoriaEnum`, `AcaoTipoCategoriaFormaEnum`, `AcaoTipoEtapaEnum`, `AcaoTipoFaixaEnum`.
- **`sigct-web` (7 arquivos, 47 ocorrências):**
  - `AreaInternaBean.java` (11), `AutenticacaoBean.java` (2), `ComumBean.java` (3), `DemandaBean.java` (7), `PainelEquipeAcionamentoBean.java` (9), `PainelEquipeBean.java` (4), `PainelEquipeSprintBean.java` (11).

---

## 3. Verificação Pós-Edição
1. Recompilar os 5 projetos Maven (`Objetos_BD`, `sigct`, `sigct-backend`, `sigct-client`, `service-now-client`) com `-Dmaven.compiler.showDeprecation=true -Dmaven.compiler.compilerArgument=-Xlint:removal`.
2. Confirmar **0 avisos** `marked for removal` em todo o workspace e executar `mvn test` em `sigct` e `Objetos_BD`.
